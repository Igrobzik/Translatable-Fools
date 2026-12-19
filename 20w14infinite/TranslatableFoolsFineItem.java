import java.util.Locale;

/**
 * Selects the fine_item texture using the language selected in Minecraft.
 * This method is called while the model's texture references are resolved,
 * so it must not depend on the resource manager already being initialized.
 */
public final class TranslatableFoolsFineItem {

    private TranslatableFoolsFineItem() {
    }

    public static ema resolve(ebq model, ema original) {
        if (model == null || original == null) {
            return original;
        }

        // Only the fine_item model is allowed to use the localized texture.
        if (!"minecraft:item/fine_item".equals(model.b)) {
            return original;
        }

        ts originalTexture = original.b();
        if (originalTexture == null
                || !"minecraft".equals(originalTexture.b())
                || !"item/fine_item".equals(originalTexture.a())) {
            // Other texture references (including missingno) are untouched.
            return original;
        }

        dkx client = dkx.x();
        if (client == null) {
            return original;
        }

        String languageCode = null;

        // Once the language manager is ready, prefer its active language.
        if (client.M() != null && client.M().b() != null) {
            languageCode = client.M().b().getCode();
        }

        // During early resource/model loading, use the already-loaded game option.
        // dkx.j and dlb.aO are present before the resource manager is created.
        if (languageCode == null || languageCode.isEmpty()) {
            languageCode = client.j.aO;
        }

        if (languageCode == null || languageCode.isEmpty()) {
            languageCode = "en_us";
        }

        languageCode = languageCode.toLowerCase(Locale.ROOT);

        if (!"ru_ru".equals(languageCode) && !"en_us".equals(languageCode)) {
            return original;
        }

        // ekk later converts this sprite ID to:
        // textures/item/fine_item_<language>.png
        ts localizedTexture = new ts(
                originalTexture.b(),
                "item/fine_item_" + languageCode
        );

        return new ema(original.a(), localizedTexture);
    }
}
