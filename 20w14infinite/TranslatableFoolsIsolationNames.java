/** Client-only entity-label translations. Does not modify CustomName or NBT. */
public final class TranslatableFoolsIsolationNames {
    private TranslatableFoolsIsolationNames() {}

    public static String getDisplayName(anb entity) {
        // Сначала проверяем наличие CustomName, чтобы не нагружать рендер обычных мобов
        ml customName = entity.R();
        if (customName == null) {
            return entity.d().getString();
        }

        String rawName = customName.getString();
        String key = null;

        // Проверяем класс сущности вместо ненадежного UUID:
        // bbm = VillagerEntity (Житель), atv = WolfEntity (Волк)
        // Если обфускация классов отличается, можно оставить проверку только по rawName
        if ("Bob".equals(rawName)) {
            key = "entity.translatable_fools.villager.bob";
        } else if ("Bob's dog".equals(rawName)) {
            key = "entity.translatable_fools.wolf.bobs_dog";
        } else if ("Bob's Other Dog".equals(rawName)) {
            key = "entity.translatable_fools.wolf.bobs_other_dog";
        } else if ("... their cousin Jim".equals(rawName)) {
            key = "entity.translatable_fools.wolf.jim";
        }

        if (key == null) {
            return entity.d().getString();
        }

        String translated = new mv(key).getString();
        // Если перевод не найден в текущем языке, возвращаем оригинальное имя
        if (key.equals(translated) || translated.isEmpty()) {
            return entity.d().getString();
        }

        return translated;
    }
}