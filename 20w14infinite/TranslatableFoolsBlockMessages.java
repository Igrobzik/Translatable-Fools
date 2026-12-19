import java.util.Arrays;

/**
 * Client-side translation for the block-built message in the 20w14infinite
 * "last page" dimension. This class never changes blocks or sends packets.
 */
public final class TranslatableFoolsBlockMessages {
   private static final String MAIN_KEY =
      "this_is_a_very_long_phrase_that_hopefully_is_not_in_any_dictionary.translation";
   private static final String ERROR_KEY = MAIN_KEY + ".error";
   private static final String MESSAGE_KEY = "message.translation.error";
   private static final String MESSAGE_SIGNATURE = " We apologise for the inconvenience.";

   private static final String MAIN_SIGNATURE = "Hello!";
   private static final String ERROR_SIGNATURE = "Uh uh uh!";

   private static dxh lastWorld;
   private static boolean handled;

   private TranslatableFoolsBlockMessages() {
   }

   public static void tick(dkx client) {
      dxh world = client.q;

      if (world != lastWorld) {
         lastWorld = world;
         handled = false;
      }

      if (world == null || client.r == null || handled) {
         return;
      }

      if (world.p instanceof cis) {
         if (matchesFirstLine(world, MAIN_SIGNATURE)) {
            handled = true;
            showTranslation(client, MAIN_KEY);
         } else if (matchesFirstLine(world, ERROR_SIGNATURE)) {
            handled = true;
            showTranslation(client, ERROR_KEY);
         }
      } else if (world.p instanceof cil) {
         handled = true;
         showTranslation(client, MESSAGE_KEY);
      }
   }

   private static void showTranslation(dkx client, String key) {
      // elf.a(String) checks whether the current language has this key.
      if (!elf.a(key)) {
         return;
      }

      // Pass an explicit empty argument array to select the String-returning
      // varargs overload rather than the boolean key-existence overload.
      String translated = elf.a(key, new Object[0]);
      if (translated == null || translated.isEmpty()) {
         return;
      }

      String[] lines = translated.split("\\n", -1);
      for (String line : lines) {
         // A literal empty chat component is visually collapsed by some chat
         // layouts, so use one space to preserve intentional blank lines.
         client.r.a(new mu(line.isEmpty() ? " " : line));
      }
   }

   /**
    * Checks the actual grass-block glyph bitmap in the world. The generator
    * uses the same chars.bin glyph data, orientation and 8x8 cell layout.
    * The first message row begins at (0, 20, 0).
    */
   private static boolean matchesFirstLine(dxh world, String expected) {
      for (int charIndex = 0; charIndex < expected.length(); charIndex++) {
         char character = expected.charAt(charIndex);
         cny glyph = new cny(new cpw(btv.an.o()), character, c.s);
         byte[] bitmap = glyph.b();
         if (bitmap == null || bitmap.length < 8) {
            return false;
         }

         fo origin = new fo(charIndex * 8, 20, 0);
         ft columnAxis = c.s.a(ft.f);
         ft rowAxis = c.s.a(ft.a);

         for (int row = 0; row < 8; row++) {
            for (int column = 0; column < 8; column++) {
               fo position = origin.a(rowAxis, row).a(columnAxis, column);
               boolean expectedGrass = (bitmap[row] & (128 >> column)) != 0;
               boolean actualGrass = world.d_(position).d() == btv.i;
               if (expectedGrass != actualGrass) {
                  return false;
               }
            }
         }
      }

      return true;
   }
   private static boolean matchesMessageDimension(dxh world) {
      cny glyph = new cny(new cpw(btv.bN.o()), 'W', c.a);
      byte[] bitmap = glyph.b();

      if (bitmap == null || bitmap.length < 8) {
         return false;
      }

      for (int row = 0; row < 8; row++) {
         for (int column = 0; column < 8; column++) {
            boolean expectedBlock = (bitmap[row] & (128 >> column)) != 0;
            fo pos = new fo(16 + column * 2, 100, row * 2);
            boolean actualBlock = world.d_(pos).d() == btv.bN;

            if (expectedBlock != actualBlock) {
               return false;
            }
         }
      }

      return true;
   }
}
