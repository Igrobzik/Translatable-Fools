/**
 * Client-only localization for the special written book in the 20w14infinite "llama" dimension.
 * Never modifies the ItemStack or its NBT.
 */
public final class TranslatableFoolsBooks {
    private static final String TARGET_ITEM = "minecraft:written_book";
    private static final String TARGET_TITLE = "A Book";
    private static final String TARGET_AUTHOR = "Developer";
    private static final String TARGET_PAGE_JSON = "{\"text\":\"Nothing to solve\"}";
    private static final String TARGET_PAGE_TEXT = "Nothing to solve";

    private static final String KEY_TITLE = "item.translatable_fools.written_book.a_book";
    private static final String KEY_AUTHOR = "item.translatable_fools.written_book.a_book.author";
    private static final String KEY_TEXT = "item.translatable_fools.written_book.a_book.text";

    private TranslatableFoolsBooks() {
    }

    private static boolean isClientThread() {
        dkx client = dkx.x();
        return client != null && client.bi();
    }

    public static boolean isTargetBook(bin stack) {
        if (stack == null || !isClientThread() || !stack.n()) {
            return false;
        }
        String itemId = gh.n.b(stack.b()).toString();
        if (!TARGET_ITEM.equals(itemId)) {
            return false;
        }
        kz tag = stack.o();
        if (tag == null) {
            return false;
        }
        if (!TARGET_TITLE.equals(tag.l("title")) || !TARGET_AUTHOR.equals(tag.l("author"))) {
            return false;
        }
        lf pages = tag.d("pages", 8);
        return pages != null
            && pages.size() == 1
            && TARGET_PAGE_JSON.equals(pages.j(0));
    }

    /** Hook for bkc.h(bin) -> ml (WrittenBookItem.getName) */
    public static ml translateTitle(bin stack, ml original) {
        if (!isTargetBook(stack)) {
            return original;
        }
        String translated = new mv(KEY_TITLE).getString();
        return KEY_TITLE.equals(translated) ? original : new mv(KEY_TITLE);
    }

    /** Hook for bkc.a(...) tooltip author string */
    public static String translateAuthor(bin stack, String originalAuthor) {
        if (!isTargetBook(stack)) {
            return originalAuthor;
        }
        String translated = new mv(KEY_AUTHOR).getString();
        return KEY_AUTHOR.equals(translated) ? originalAuthor : translated;
    }

    /** Hook for aco.b(int) -> ml inside dqo.a(IIF)V (BookViewScreen.render) */
    public static ml getPageComponent(aco access, int pageIndex) {
        ml original = access.b(pageIndex);
        if (pageIndex != 0 || access.a() != 1 || original == null || !isClientThread()) {
            return original;
        }
        if (TARGET_PAGE_TEXT.equals(original.getString())) {
            String translated = new mv(KEY_TEXT).getString();
            if (!KEY_TEXT.equals(translated)) {
                return new mv(KEY_TEXT);
            }
        }
        return original;
    }
}
