import java.util.function.Function;

/**
 * Client-only replacement for special signs in 20w14infinite.
 *
 * The sign block entity and its NBT are never modified. The renderer asks this
 * class for the cached line text; only the returned display string is changed.
 */
public final class TranslatableFoolsSigns {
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

    private static final String[] THIS_IS_NOT_A_SIGN = {
        "missing.sign.not_a_sign.text1",
        "missing.sign.not_a_sign.text2",
        "missing.sign.not_a_sign.text3",
        "missing.sign.not_a_sign.text4"
    };

    private static final String[] ENJOY = {
        "llama.sign.enjoy.text1",
        "llama.sign.enjoy.text2",
        "llama.sign.enjoy.text3",
        "llama.sign.enjoy.text4"
    };

    private static final String[] RELAX = {
        "llama.sign.relax.text1",
        "llama.sign.relax.text2",
        "llama.sign.relax.text3",
        "llama.sign.relax.text4"
    };

    private static final String[] UNDER_CONSTRUCTION = {
        "custom.sign.under_construction.text1",
        "custom.sign.under_construction.text2",
        "custom.sign.under_construction.text3",
        "custom.sign.under_construction.text4"
    };

    private static final String[] IOU_CUSTOM_WORLDS = {
        "custom.sign.iou.text1",
        "custom.sign.iou.text2",
        "custom.sign.iou.text3",
        "custom.sign.iou.text4"
    };

    private static final String[] PATIENCE = {
        "ant.sign.patience.text1",
        "ant.sign.patience.text2",
        "ant.sign.patience.text3",
        "ant.sign.patience.text4"
    };

    private static final String[] I_LIED = {
        "nothing.sign.i_lied.text1",
        "nothing.sign.i_lied.text2",
        "nothing.sign.i_lied.text3",
        "nothing.sign.i_lied.text4"
    };

    private TranslatableFoolsSigns() {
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

        if (line < 0 || line >= 4 || sign == null) {
            return original;
        }

        String[] keys = getTranslationKeys(sign);
        if (keys == null) {
            return original;
        }

        String key = keys[line];

        try {
            String translated = new mv(key).getString();
            return key.equals(translated) ? original : translated;
        } catch (RuntimeException ignored) {
            return original;
        }
    }

    private static String safeLine(ccq sign, int index) {
        ml component = sign.a(index);
        return component == null ? "" : component.getString();
    }

    private static String[] getTranslationKeys(ccq sign) {
        bhi color = sign.g();
        String line1 = safeLine(sign, 0);
        String line2 = safeLine(sign, 1);
        String line3 = safeLine(sign, 2);
        String line4 = safeLine(sign, 3);

        // Color: "black" (bhi.p)
        if (color == bhi.p) {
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

            if ("This is not a sign".equals(line1)
                && "".equals(line2)
                && "".equals(line3)
                && "".equals(line4)) {
                return THIS_IS_NOT_A_SIGN;
            }

            if ("".equals(line1)
                && "UNDER".equals(line2)
                && "CONSTRUCTION".equals(line3)
                && "".equals(line4)) {
                return UNDER_CONSTRUCTION;
            }

            if ("".equals(line1)
                && "IOU".equals(line2)
                && "1x Custom Worlds".equals(line3)
                && "".equals(line4)) {
                return IOU_CUSTOM_WORLDS;
            }

            if ("".equals(line1)
                && "PATIENCE".equals(line2)
                && "".equals(line3)
                && "".equals(line4)) {
                return PATIENCE;
            }

            if ("".equals(line1)
                && "Ha! I lied!".equals(line2)
                && "This isn't nothing!".equals(line3)
                && "".equals(line4)) {
                return I_LIED;
            }
        }

        // Color: "light_blue" (bhi.d)
        if (color == bhi.d
            && "".equals(line1)
            && "ENJOY!".equals(line2)
            && "".equals(line3)
            && "".equals(line4)) {
            return ENJOY;
        }

        // Color: "red" (bhi.o)
        if (color == bhi.o
            && "".equals(line1)
            && "RELAX!".equals(line2)
            && "".equals(line3)
            && "".equals(line4)) {
            return RELAX;
        }

        return null;
    }
}
