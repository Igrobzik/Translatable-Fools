import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.jar.JarEntry;
import java.util.jar.JarFile;
import org.objectweb.asm.ClassReader;
import org.objectweb.asm.ClassVisitor;
import org.objectweb.asm.ClassWriter;
import org.objectweb.asm.MethodVisitor;
import org.objectweb.asm.Opcodes;

/** Build-time patcher: injects the client-only last-page translation tick. */
public final class Patch20w14Client {
   private Patch20w14Client() {
   }

   public static void main(String[] args) throws Exception {
      if (args.length != 2) {
         throw new IllegalArgumentException("Usage: Patch20w14Client <client.jar> <output-dkx.class>");
      }

      byte[] original;
      try (JarFile jar = new JarFile(args[0])) {
         JarEntry entry = jar.getJarEntry("dkx.class");
         if (entry == null) {
            throw new IllegalStateException("dkx.class was not found in the original client JAR");
         }
         try (InputStream in = jar.getInputStream(entry);
              ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[8192];
            int read;
            while ((read = in.read(buffer)) != -1) {
               out.write(buffer, 0, read);
            }
            original = out.toByteArray();
         }
      }

      final boolean[] patched = new boolean[1];
      ClassReader reader = new ClassReader(original);
      ClassWriter writer = new ClassWriter(reader, ClassWriter.COMPUTE_MAXS);
      ClassVisitor visitor = new ClassVisitor(Opcodes.ASM9, writer) {
         @Override
         public MethodVisitor visitMethod(int access, String name, String descriptor,
                                          String signature, String[] exceptions) {
            MethodVisitor method = super.visitMethod(access, name, descriptor, signature, exceptions);
            if (!"p".equals(name) || !"()V".equals(descriptor)) {
               return method;
            }
            if (patched[0]) {
               throw new IllegalStateException("Found more than one dkx.p()V method");
            }
            patched[0] = true;
            return new MethodVisitor(Opcodes.ASM9, method) {
               @Override
               public void visitCode() {
                  super.visitCode();
                  super.visitVarInsn(Opcodes.ALOAD, 0);
                  super.visitMethodInsn(
                     Opcodes.INVOKESTATIC,
                     "TranslatableFoolsBlockMessages",
                     "tick",
                     "(Ldkx;)V",
                     false
                  );
               }
            };
         }
      };

      reader.accept(visitor, 0);
      if (!patched[0]) {
         throw new IllegalStateException("Could not find dkx.p()V in the original client class");
      }

      Files.write(Paths.get(args[1]), writer.toByteArray());
      System.out.println("Patched dkx.p()V successfully.");
   }
}
