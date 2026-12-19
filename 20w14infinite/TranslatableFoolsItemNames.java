/**
 * Client-only localization hook for one custom item display name in Minecraft 20w14∞.
 *
 * The hook is intended to be called from bin.r() after the custom display.Name
 * JSON has been parsed into an ml component, and before that component is returned.
 *
 * It does not modify the ItemStack, its NBT, or send anything to the server.
 */
public final class TranslatableFoolsItemNames {
    private static final String TARGET_ITEM = "minecraft:iron_sword";
    private static final String TARGET_NAME = "Stabby McStabface";
    private static final String TRANSLATION_KEY =
        "item.translatable_fools.iron_sword.stabby_mcstabface";

    private TranslatableFoolsItemNames() {
    }

    /**
     * Replaces the exact custom display name with a normal translatable component.
     *
     * @param stack    the ItemStack whose display.Name was parsed
     * @param original parsed component from display.Name
     * @return a translation component on the client thread, otherwise original
     */
    public static ml translate(bin stack, ml original) {
        if (stack == null || original == null) {
            return original;
        }

        // dkx.x() is the client singleton. bi() is true only on its client thread.
        dkx client = dkx.x();
        if (client == null || !client.bi()) {
            return original;
        }

        // Do not affect other items.
        String itemId = gh.n.b(stack.b()).toString();
        if (!TARGET_ITEM.equals(itemId)) {
            return original;
        }

        // Match the supplied JSON shape: {"text":"Stabby McStabface"}.
        // Requiring a plain text root and no siblings avoids matching larger components.
        if (!(original instanceof mu)) {
            return original;
        }

        mu textComponent = (mu) original;
        if (!TARGET_NAME.equals(textComponent.i()) || !textComponent.a().isEmpty()) {
            return original;
        }

        // The normal language manager resolves this key for the current client language.
        return new mv(TRANSLATION_KEY);
    }
}
