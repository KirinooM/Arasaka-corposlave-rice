#!/usr/bin/env python3
"""Add a display-only 700ms decoy glyph animation to hyprlock v0.9.7.

No password content, auth flow, or PAM sources are read or modified.
Runs against a checkout of the official tagged upstream source.
"""
from pathlib import Path
import sys


def replace_once(text: str, before: str, after: str, label: str) -> str:
    matches = text.count(before)
    if matches != 1:
        raise RuntimeError(f"Expected one '{label}' anchor, found {matches}. Upstream source may differ; stopping safely.")
    return text.replace(before, after, 1)


def apply(root: Path):
    version = (root / "VERSION").read_text().strip()
    if version != "0.9.7":
        raise RuntimeError(f"This patch targets upstream v0.9.7 only (checkout is v{version}).")

    header = root / "src/renderer/widgets/PasswordInputField.hpp"
    source = root / "src/renderer/widgets/PasswordInputField.cpp"
    h = header.read_text()
    s = source.read_text()
    if "corposlave-scramble-700ms" in h or "corposlave-scramble-700ms" in s:
        raise RuntimeError("The source already appears patched; refusing to apply twice.")

    h = replace_once(h, '#include <unordered_map>\n', '#include <unordered_map>\n#include <array>\n#include <chrono>\n', 'include')
    h = replace_once(h, '    void                     updateDots();\n', '    void                     updateDots();\n    void                     updateScramble();\n    void                     onScrambleTick();\n', 'methods')
    h = replace_once(h, '''    struct {
        PHLANIMVAR<float> a;
''', '''    // corposlave-scramble-700ms: visual-only decoys indexed by password LENGTH.
    // Deliberately no access to the password buffer or authentication logic.
    static constexpr size_t SCRAMBLE_GLYPH_COUNT = 14;
    struct {
        std::array<ResourceID, SCRAMBLE_GLYPH_COUNT> glyphIDs{};
        std::vector<std::chrono::steady_clock::time_point> enteredAt;
        ASP<CTimer> tickTimer = nullptr;
    } scramble;

    struct {
        PHLANIMVAR<float> a;
''', 'struct')

    s = replace_once(s, 'using namespace Hyprutils::String;\n', '''using namespace Hyprutils::String;

// Deliberately not derived from any entered password characters.
static constexpr std::array<const char*, 14> CORPOSLAVE_SCRAMBLE_GLYPHS = {
    "A", "R", "S", "K", "0", "7", "X", "9", "#", "%", "?", "Z", "3", "&"
};
''', 'glyphs')

    s = replace_once(s, '''    // request the inital placeholder asset
    updatePlaceholder();
''', '''    // Load the 14 decoy glyphs once; drawing uses these static textures.
    // The source is never the password; only the current masked length matters.
    const int SCRAMBLE_FONT_SIZE = std::max(14, (int)(std::nearbyint(configSize.y * dots.size * 0.5f) * 2.f));
    for (size_t i = 0; i < CORPOSLAVE_SCRAMBLE_GLYPHS.size(); ++i) {
        Hyprgraphics::CTextResource::STextResourceData req;
        req.text     = CORPOSLAVE_SCRAMBLE_GLYPHS[i];
        req.font     = "monospace";
        req.color    = colorConfig.font.asRGB();
        req.fontSize = SCRAMBLE_FONT_SIZE;
        scramble.glyphIDs[i] = g_asyncResourceManager->requestText(req, AWP<IWidget>(m_self));
    }

    // request the inital placeholder asset
    updatePlaceholder();
''', 'configure')

    s = replace_once(s, '''void CPasswordInputField::reset() {
    if (fade.fadeOutTimer) {
        fade.fadeOutTimer->cancel();
        fade.fadeOutTimer.reset();
    }

    if (g_pHyprlock->isTerminating())
''', '''void CPasswordInputField::reset() {
    if (fade.fadeOutTimer) {
        fade.fadeOutTimer->cancel();
        fade.fadeOutTimer.reset();
    }
    if (scramble.tickTimer) {
        scramble.tickTimer->cancel();
        scramble.tickTimer.reset();
    }
    scramble.enteredAt.clear();

    if (g_pHyprlock->isTerminating())
''', 'reset timers')

    s = replace_once(s, '''    if (placeholder.asset)
        g_asyncResourceManager->unload(placeholder.asset);
''', '''    for (auto& id : scramble.glyphIDs) {
        if (id && g_asyncResourceManager)
            g_asyncResourceManager->unloadById(id);
        id = 0;
    }

    if (placeholder.asset)
        g_asyncResourceManager->unload(placeholder.asset);
''', 'reset assets')

    s = replace_once(s, '''bool CPasswordInputField::draw(const SRenderData& data) {
''', '''// Each newly entered character scrambles for 700ms, then becomes a normal dot.
// Timer is only active while at least one character is scrambling (~20 ticks).
void CPasswordInputField::updateScramble() {
    const auto NOW = std::chrono::steady_clock::now();
    if (scramble.enteredAt.size() > passwordLength)
        scramble.enteredAt.resize(passwordLength);
    else if (scramble.enteredAt.size() < passwordLength)
        scramble.enteredAt.resize(passwordLength, NOW);

    bool active = false;
    if (!checkWaiting) {
        for (const auto& start : scramble.enteredAt) {
            if (NOW - start < std::chrono::milliseconds(700)) {
                active = true;
                break;
            }
        }
    }

    if (!active) {
        if (scramble.tickTimer) {
            scramble.tickTimer->cancel();
            scramble.tickTimer.reset();
        }
    } else if (!scramble.tickTimer) {
        scramble.tickTimer = g_pHyprlock->addTimer(std::chrono::milliseconds(45), [REF = m_self](auto, auto) {
            if (const auto P = REF.lock(); P)
                P->onScrambleTick();
        }, nullptr);
    }
}

void CPasswordInputField::onScrambleTick() {
    scramble.tickTimer.reset();
    if (!g_pHyprlock->isFadingOutOrTerminating())
        g_pHyprlock->renderOutput(outputStringPort);
}

bool CPasswordInputField::draw(const SRenderData& data) {
''', 'scramble methods')

    s = replace_once(s, '''    updateFade();
    updateDots();
    updateColors();
''', '''    updateFade();
    updateDots();
    updateScramble();
    updateColors();
''', 'draw hookup')

    s = replace_once(s, '''            if (!dots.textFormat.empty()) {
                if (!dots.textAsset) {
                    forceReload = true;
                    fontCol.a   = DOTALPHA;
                    break;
                }

                g_pRenderer->renderTexture(box, *dots.textAsset, fontCol.a, dots.rounding);
            } else
                g_pRenderer->renderRect(box, fontCol, dots.rounding);
''', '''            // Draw a fake changing glyph for this slot for exactly 700ms.
            // Then retain the original Hyprlock masked dot behavior.
            bool drewDecoy = false;
            if (!checkWaiting && (size_t)i < scramble.enteredAt.size()) {
                const auto elapsed = std::chrono::steady_clock::now() - scramble.enteredAt[i];
                if (elapsed >= std::chrono::steady_clock::duration::zero() && elapsed < std::chrono::milliseconds(700)) {
                    const auto tick = std::chrono::duration_cast<std::chrono::milliseconds>(elapsed).count() / 45;
                    const size_t glyphIndex = ((size_t)i * 13 + (size_t)tick * 7 + ((size_t)tick * (size_t)tick) % 11) % SCRAMBLE_GLYPH_COUNT;
                    const auto asset = g_asyncResourceManager->getAssetByID(scramble.glyphIDs[glyphIndex]);
                    if (asset) {
                        g_pRenderer->renderTexture(box, *asset, fontCol.a, 0);
                        drewDecoy = true;
                    } else
                        forceReload = true;
                }
            }

            if (!drewDecoy) {
                if (!dots.textFormat.empty()) {
                    if (!dots.textAsset) {
                        forceReload = true;
                        fontCol.a   = DOTALPHA;
                        break;
                    }
                    g_pRenderer->renderTexture(box, *dots.textAsset, fontCol.a, dots.rounding);
                } else
                    g_pRenderer->renderRect(box, fontCol, dots.rounding);
            }
''', 'render loop')

    # No partial modifications if upstream anchors don't match.
    header.write_text(h)
    source.write_text(s)
    print("Patched only PasswordInputField.hpp and PasswordInputField.cpp.")
    print("Animation: fake glyphs for 700 ms per new character, then stock Hyprlock masked dots.")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: apply_scramble.py /path/to/hyprlock/source")
    try:
        apply(Path(sys.argv[1]).expanduser().resolve())
    except (RuntimeError, FileNotFoundError) as e:
        sys.exit(f"Patch stopped safely: {e}")
