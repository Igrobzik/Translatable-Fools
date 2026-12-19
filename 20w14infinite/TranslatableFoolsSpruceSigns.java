import java.util.function.Function;

/**
 * Client-only replacement for the two special spruce signs in 20w14infinite.
 *
 * The sign block entity and its NBT are never modified. The renderer asks this
 * class for the cached line text; only the returned display string is changed.
 */
public final class TranslatableFoolsSpruceSigns {
    private static final String[] GO_AWAY = {
        "isolation.sign.go_away.text1",
        "isolation.sign.go_away.text2",
        "isolation.sign.go_away.text3",
        "isolation.sign.go_away.text4"
    };

    private static final String[] INGEN_REKLAM_TACK = {
        "isolation.sign.ingen_reklam_tack.text1",
        "isolation.sign.ingen_reklam_tack.text2",
        "isolation.sign.ingen_reklam_tack.text3",
        "isolation.sign.ingen_reklam_tack.text4"
    };

    private TranslatableFoolsSpruceSigns() {
    }

    /**
     * Replacement for ccq.a(int, Function). Keeping the original call here
     * preserves Minecraft's normal line wrapping and cached source text.
     */
    public static String getLine(
        ccq sign,
        int line,
        Function<ml, String> renderer
    ) {
        String original = sign.a(line, renderer);

        if (line < 0 || line >= 4 || !isTargetSign(sign)) {
            return original;
        }

        String[] keys = getTranslationKeys(sign);
        if (keys == null) {
            return original;
        }

        String key = keys[line];

        try {
            String translated = new mv(key).getString();

            // An untranslated key is returned literally by Minecraft.
            // Empty translations are valid and must not fall back.
            return key.equals(translated) ? original : translated;
        } catch (RuntimeException ignored) {
            return original;
        }
    }

    private static boolean isTargetSign(ccq sign) {
        if (sign == null || sign.p() == null) {
            return false;
        }

        // Restrict the replacement to the standing spruce_sign block,
        // not wall signs or signs made from other wood.
        if (sign.p().d() != btv.ca) {
            return false;
        }

        // Both source NBT examples specify Color: "black".
        if (sign.g() != bhi.p) {
            return false;
        }

        return true;
    }

    private static String[] getTranslationKeys(ccq sign) {
        String line1 = sign.a(0).getString();
        String line2 = sign.a(1).getString();
        String line3 = sign.a(2).getString();
        String line4 = sign.a(3).getString();

        if ("".equals(line1)
            && "GO AWAY!".equals(line2)
            && "".equals(line3)
            && "".equals(line4)) {
            return GO_AWAY;
        }

        if ("INGEN".equals(line1)
            && "REKLAM".equals(line2)
            && "TACK!".equals(line3)
            && "".equals(line4)) {
            return INGEN_REKLAM_TACK;
        }

        return null;
    }
}
