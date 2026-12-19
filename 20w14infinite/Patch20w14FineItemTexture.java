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

/**
 * Patches the client model texture-reference resolver ebq.c(String).
 * It leaves the global sprite-to-PNG resolver ekk.b(ts) unchanged and
 * delegates only the resolved fine_item texture to TranslatableFoolsFineItem.
 */
public final class Patch20w14FineItemTexture {
    private Patch20w14FineItemTexture() {
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 2) {
            throw new IllegalArgumentException(
                "Usage: Patch20w14FineItemTexture <client.jar> <output-ebq.class>"
            );
        }

        byte[] original;
        try (JarFile jar = new JarFile(args[0])) {
            JarEntry entry = jar.getJarEntry("ebq.class");
            if (entry == null) {
                throw new IllegalStateException("ebq.class was not found in the original client JAR");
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

        final int[] targetMethods = new int[1];
        final int[] patchedReturns = new int[1];

        ClassReader reader = new ClassReader(original);
        ClassWriter writer = new ClassWriter(reader, ClassWriter.COMPUTE_MAXS);
        ClassVisitor visitor = new ClassVisitor(Opcodes.ASM9, writer) {
            @Override
            public MethodVisitor visitMethod(int access, String name,
                                             String descriptor, String signature,
                                             String[] exceptions) {
                MethodVisitor method = super.visitMethod(
                    access, name, descriptor, signature, exceptions
                );

                if (!"c".equals(name) || !"(Ljava/lang/String;)Lema;".equals(descriptor)) {
                    return method;
                }

                targetMethods[0]++;
                if (targetMethods[0] > 1) {
                    throw new IllegalStateException("Found multiple ebq.c(String):ema methods");
                }

                return new MethodVisitor(Opcodes.ASM9, method) {
                    @Override
                    public void visitInsn(int opcode) {
                        if (opcode == Opcodes.ARETURN) {
                            // Stack before: [ema]
                            // Stack after ALOAD 0 + SWAP: [ebq, ema]
                            // The helper returns the possibly replaced ema.
                            super.visitVarInsn(Opcodes.ALOAD, 0);
                            super.visitInsn(Opcodes.SWAP);
                            super.visitMethodInsn(
                                Opcodes.INVOKESTATIC,
                                "TranslatableFoolsFineItem",
                                "resolve",
                                "(Lebq;Lema;)Lema;",
                                false
                            );
                            patchedReturns[0]++;
                        }
                        super.visitInsn(opcode);
                    }
                };
            }
        };

        reader.accept(visitor, 0);

        if (targetMethods[0] != 1) {
            throw new IllegalStateException(
                "Expected exactly one ebq.c(Ljava/lang/String;)Lema; method; found "
                + targetMethods[0]
            );
        }
        if (patchedReturns[0] == 0) {
            throw new IllegalStateException("No ARETURN instructions were patched in ebq.c(String)");
        }

        Files.write(Paths.get(args[1]), writer.toByteArray());
        System.out.println(
            "Patched ebq.c(String):ema successfully; "
            + patchedReturns[0] + " return(s) instrumented."
        );
    }
}
