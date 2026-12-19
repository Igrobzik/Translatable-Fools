
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

public final class TranslatableFoolsOrdersBook {

    private static final String TITLE_KEY =
        "item.translatable_fools.orders.title";

    private static final String AUTHOR_KEY =
        "item.translatable_fools.orders.author";

    private static final String VERB_PREFIX =
        "book.translatable_fools.orders.verb.";

    private static final String OBJECT_PREFIX =
        "book.translatable_fools.orders.object.";

    private static final Set<String> VERBS = new HashSet<String>(
        Arrays.asList(
            "capture",
            "destroy",
            "cut",
            "find",
            "obliterate",
            "discover",
            "observe",
            "reinforce",
            "build",
            "deploy",
            "restore",
            "deliver"
        )
    );

    private static final Set<String> OBJECTS = new HashSet<String>(
        Arrays.asList(
            "cheese",
            "footprints",
            "bananas",
            "toeshoes",
            "mah brewskis",
            "bicycle build for two",
            "my canoe",
            "Minecraft 3D: Lost Floppies",
            "content",
            "those pesky modders",
            "license-free mappings",
            "those VHS",
            "pre-mixed coctails",
            "quasi-connectivity"
        )
    );

    private TranslatableFoolsOrdersBook() {
    }

    /**
     * Проверяет, является ли страница содержимым Orders.
     */
    public static boolean isOrdersPage(String page) {
        if (page == null) {
            return false;
        }

        int separator = page.indexOf(" §k");

        if (separator <= 0) {
            return false;
        }

        String verb = page.substring(0, separator);
        String object = page.substring(separator + 3);

        return VERBS.contains(verb)
            && OBJECTS.contains(object);
    }

    /**
     * Переводит содержимое страницы.
     */
    public static String translatePage(String page) {
        if (!isOrdersPage(page)) {
            return page;
        }

        int separator = page.indexOf(" §k");

        String verb = page.substring(0, separator);
        String object = page.substring(separator + 3);

        String translatedVerb = translate(
            VERB_PREFIX + verb,
            verb
        );

        String translatedObject = translate(
            OBJECT_PREFIX + objectKey(object),
            object
        );

        return translatedVerb + " §k" + translatedObject;
    }

    /**
     * Переводит название книги.
     */
    public static String translateTitle(String title) {
        if (!"Orders".equals(title)) {
            return title;
        }

        return translate(TITLE_KEY, title);
    }

    /**
     * Переводит авторство, сохраняя §k.
     */
    public static String translateAuthor(String author) {
        if (author == null) {
            return null;
        }

        if (author.startsWith("§k")) {
            String name = author.substring(2);

            if ("Deepest Lore".equals(name)) {
                return "§k" + translate(AUTHOR_KEY, name);
            }

            return author;
        }

        if ("Deepest Lore".equals(author)) {
            return translate(AUTHOR_KEY, author);
        }

        return author;
    }

    private static String objectKey(String object) {
        switch (object) {
            case "mah brewskis":
                return "mah_brewskis";

            case "bicycle build for two":
                return "bicycle_build_for_two";

            case "my canoe":
                return "my_canoe";

            case "Minecraft 3D: Lost Floppies":
                return "minecraft_3d_lost_floppies";

            case "those pesky modders":
                return "those_pesky_modders";

            case "license-free mappings":
                return "license_free_mappings";

            case "those VHS":
                return "those_vhs";

            case "pre-mixed coctails":
                return "pre_mixed_coctails";

            case "quasi-connectivity":
                return "quasi_connectivity";

            default:
                return object;
        }
    }

    private static String translate(
        String key,
        String fallback
    ) {
        try {
            if (!elf.a(key)) {
                return fallback;
            }

            String result = elf.a(key, new Object[0]);

            if (result == null || result.isEmpty()) {
                return fallback;
            }

            return result;
        } catch (Throwable ignored) {
            return fallback;
        }
    }
}
