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
 * Replaces the fine_item model's default texture template (iu.aJ) with
 * TranslatableFoolsFineItem.createModel() in id.a()V.
 */
public final class Patch20w14FineItemModel {
    private Patch20w14FineItemModel() {
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 2) {
            throw new IllegalArgumentException(
                "Usage: Patch20w14FineItemModel <client.jar> <output-id.class>"
            );
        }

        byte[] original;
        try (JarFile jar = new JarFile(args[0])) {
            JarEntry entry = jar.getJarEntry("id.class");
            if (entry == null) {
                throw new IllegalStateException("id.class was not found in the original client JAR");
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
        final boolean[] fineItemFieldFound = new boolean[1];
        final int[] replacements = new int[1];

        ClassReader reader = new ClassReader(original);
        ClassWriter writer = new ClassWriter(reader, ClassWriter.COMPUTE_MAXS);
        ClassVisitor visitor = new ClassVisitor(Opcodes.ASM9, writer) {
            @Override
            public MethodVisitor visitMethod(int access, String name, String descriptor,
                                             String signature, String[] exceptions) {
                MethodVisitor method = super.visitMethod(access, name, descriptor, signature, exceptions);
                if (!"a".equals(name) || !"()V".equals(descriptor)) {
                    return method;
                }
                if (methodFound[0]) {
                    throw new IllegalStateException("Found more than one id.a()V method");
                }
                methodFound[0] = true;

                return new MethodVisitor(Opcodes.ASM9, method) {
                    private boolean afterFineItem;

                    @Override
                    public void visitFieldInsn(int opcode, String owner, String fieldName, String fieldDescriptor) {
                        if (afterFineItem) {
                            if (opcode == Opcodes.GETSTATIC
                                    && "iu".equals(owner)
                                    && "aJ".equals(fieldName)
                                    && "Lit;".equals(fieldDescriptor)) {
                                super.visitMethodInsn(
                                    Opcodes.INVOKESTATIC,
                                    "TranslatableFoolsFineItem",
                                    "createModel",
                                    "()Lit;",
                                    false
                                );
                                replacements[0]++;
                                afterFineItem = false;
                                return;
                            }
                            afterFineItem = false;
                        }

                        if (opcode == Opcodes.GETSTATIC
                                && "bio".equals(owner)
                                && "rs".equals(fieldName)
                                && "Lbii;".equals(fieldDescriptor)) {
                            fineItemFieldFound[0] = true;
                            afterFineItem = true;
                        }
                        super.visitFieldInsn(opcode, owner, fieldName, fieldDescriptor);
                    }

                    @Override
                    public void visitInsn(int opcode) {
                        afterFineItem = false;
                        super.visitInsn(opcode);
                    }

                    @Override
                    public void visitVarInsn(int opcode, int var) {
                        afterFineItem = false;
                        super.visitVarInsn(opcode, var);
                    }

                    @Override
                    public void visitMethodInsn(int opcode, String owner, String methodName,
                                                String methodDescriptor, boolean isInterface) {
                        afterFineItem = false;
                        super.visitMethodInsn(opcode, owner, methodName, methodDescriptor, isInterface);
                    }
                };
            }
        };

        reader.accept(visitor, 0);
        if (!methodFound[0]) {
            throw new IllegalStateException("Could not find id.a()V in the original client class");
        }
        if (!fineItemFieldFound[0] || replacements[0] != 1) {
            throw new IllegalStateException(
                "Expected exactly one bio.rs / iu.aJ fine_item model registration; found " + replacements[0]
            );
        }

        Files.write(Paths.get(args[1]), writer.toByteArray());
        System.out.println("Patched id.a()V successfully (fine_item model texture is language-aware).");
    }
}
