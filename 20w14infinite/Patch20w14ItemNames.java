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
 * Build-time patcher for Minecraft 20w14infinite.
 * Inserts TranslatableFoolsItemNames.translate(this, result) into every
 * return path of ItemStack.r()Lml; without recompiling the decompiled client.
 */
public final class Patch20w14ItemNames {
    private Patch20w14ItemNames() {
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 2) {
            throw new IllegalArgumentException(
                "Usage: Patch20w14ItemNames <client.jar> <output-bin.class>"
            );
        }

        byte[] original;
        try (JarFile jar = new JarFile(args[0])) {
            JarEntry entry = jar.getJarEntry("bin.class");
            if (entry == null) {
                throw new IllegalStateException("bin.class was not found in the original client JAR");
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

        final boolean[] methodFound = new boolean[1];
        final int[] returnCount = new int[1];
        ClassReader reader = new ClassReader(original);
        ClassWriter writer = new ClassWriter(reader, ClassWriter.COMPUTE_MAXS);
        ClassVisitor visitor = new ClassVisitor(Opcodes.ASM9, writer) {
            @Override
            public MethodVisitor visitMethod(int access, String name, String descriptor,
                                             String signature, String[] exceptions) {
                MethodVisitor method = super.visitMethod(access, name, descriptor, signature, exceptions);
                if (!"r".equals(name) || !"()Lml;".equals(descriptor)) {
                    return method;
                }
                if (methodFound[0]) {
                    throw new IllegalStateException("Found more than one bin.r()Lml; method");
                }
                methodFound[0] = true;
                return new MethodVisitor(Opcodes.ASM9, method) {
                    @Override
                    public void visitInsn(int opcode) {
                        if (opcode == Opcodes.ARETURN) {
                            // Stack before: [ml]
                            // Stack after ALOAD 0 + SWAP: [bin, ml]
                            super.visitVarInsn(Opcodes.ALOAD, 0);
                            super.visitInsn(Opcodes.SWAP);
                            super.visitMethodInsn(
                                Opcodes.INVOKESTATIC,
                                "TranslatableFoolsItemNames",
                                "translate",
                                "(Lbin;Lml;)Lml;",
                                false
                            );
                            returnCount[0]++;
                        }
                        super.visitInsn(opcode);
                    }
                };
            }
        };

        reader.accept(visitor, 0);
        if (!methodFound[0]) {
            throw new IllegalStateException("Could not find bin.r()Lml; in the original client class");
        }
        if (returnCount[0] == 0) {
            throw new IllegalStateException("Found bin.r()Lml; but no ARETURN instruction to patch");
        }

        Files.write(Paths.get(args[1]), writer.toByteArray());
        System.out.println("Patched bin.r()Lml; successfully (" + returnCount[0] + " return paths).");
    }
}
