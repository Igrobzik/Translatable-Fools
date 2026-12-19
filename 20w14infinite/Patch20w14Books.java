import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.jar.JarEntry;
import java.util.jar.JarFile;
import org.objectweb.asm.ClassReader;
import org.objectweb.asm.ClassVisitor;
import org.objectweb.asm.ClassWriter;
import org.objectweb.asm.MethodVisitor;
import org.objectweb.asm.Opcodes;

/**
 * Patches bkc.class (WrittenBookItem) and dqo.class (BookViewScreen) in 20w14infinite.
 */
public final class Patch20w14Books {
    private Patch20w14Books() {
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 2) {
            throw new IllegalArgumentException("Usage: Patch20w14Books <client.jar> <output-dir>");
        }

        Path outputDir = Paths.get(args[1]);
        try (JarFile jar = new JarFile(args[0])) {
            byte[] patchedBkc = patchBkc(readEntry(jar, "bkc.class"));
            Files.write(outputDir.resolve("bkc.class"), patchedBkc);
            System.out.println("Patched bkc.class (book title & author tooltip) successfully.");

            byte[] patchedDqo = patchDqo(readEntry(jar, "dqo.class"));
            Files.write(outputDir.resolve("dqo.class"), patchedDqo);
            System.out.println("Patched dqo.class (book page view) successfully.");
        }
    }

    private static byte[] readEntry(JarFile jar, String entryName) throws Exception {
        JarEntry entry = jar.getJarEntry(entryName);
        if (entry == null) {
            throw new IllegalStateException(entryName + " was not found in client JAR");
        }
        try (InputStream in = jar.getInputStream(entry);
             ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            byte[] buf = new byte[8192];
            int read;
            while ((read = in.read(buf)) != -1) {
                out.write(buf, 0, read);
            }
            return out.toByteArray();
        }
    }

    private static byte[] patchBkc(byte[] original) {
        final int[] titleReturns = {0};
        final int[] authorHooks = {0};

        ClassReader reader = new ClassReader(original);
        ClassWriter writer = new ClassWriter(reader, ClassWriter.COMPUTE_MAXS);

        reader.accept(new ClassVisitor(Opcodes.ASM9, writer) {
            @Override
            public MethodVisitor visitMethod(int access, String name, String desc, String sig, String[] ex) {
                MethodVisitor mv = super.visitMethod(access, name, desc, sig, ex);

                // 1. WrittenBookItem.h(bin) -> ml (display name)
                if ("h".equals(name) && "(Lbin;)Lml;".equals(desc)) {
                    return new MethodVisitor(Opcodes.ASM9, mv) {
                        @Override
                        public void visitInsn(int opcode) {
                            if (opcode == Opcodes.ARETURN) {
                                // Stack: [ml] -> load stack (arg 1), swap -> [bin, ml]
                                super.visitVarInsn(Opcodes.ALOAD, 1);
                                super.visitInsn(Opcodes.SWAP);
                                super.visitMethodInsn(
                                    Opcodes.INVOKESTATIC,
                                    "TranslatableFoolsBooks",
                                    "translateTitle",
                                    "(Lbin;Lml;)Lml;",
                                    false
                                );
                                titleReturns[0]++;
                            }
                            super.visitInsn(opcode);
                        }
                    };
                }

                // 2. WrittenBookItem.a(bin, bnx, List, bjw) -> void (tooltip)
                if ("a".equals(name) && "(Lbin;Lbnx;Ljava/util/List;Lbjw;)V".equals(desc)) {
                    return new MethodVisitor(Opcodes.ASM9, mv) {
                        private boolean sawByAuthor;

                        @Override
                        public void visitLdcInsn(Object value) {
                            if ("book.byAuthor".equals(value)) {
                                sawByAuthor = true;
                            }
                            super.visitLdcInsn(value);
                        }

                        @Override
                        public void visitInsn(int opcode) {
                            if (sawByAuthor && opcode == Opcodes.AASTORE) {
                                // Stack before AASTORE: [Object[], int 0, String author]
                                super.visitVarInsn(Opcodes.ALOAD, 1);
                                super.visitInsn(Opcodes.SWAP);
                                super.visitMethodInsn(
                                    Opcodes.INVOKESTATIC,
                                    "TranslatableFoolsBooks",
                                    "translateAuthor",
                                    "(Lbin;Ljava/lang/String;)Ljava/lang/String;",
                                    false
                                );
                                sawByAuthor = false;
                                authorHooks[0]++;
                            }
                            super.visitInsn(opcode);
                        }
                    };
                }

                return mv;
            }
        }, 0);

        if (titleReturns[0] == 0 || authorHooks[0] != 1) {
            throw new IllegalStateException(
                "Unexpected bkc.class patch counts: titleReturns=" + titleReturns[0] + ", authorHooks=" + authorHooks[0]
            );
        }
        return writer.toByteArray();
    }

    private static byte[] patchDqo(byte[] original) {
        final int[] pageCalls = {0};

        ClassReader reader = new ClassReader(original);
        ClassWriter writer = new ClassWriter(reader, ClassWriter.COMPUTE_MAXS);

        reader.accept(new ClassVisitor(Opcodes.ASM9, writer) {
            @Override
            public MethodVisitor visitMethod(int access, String name, String desc, String sig, String[] ex) {
                MethodVisitor mv = super.visitMethod(access, name, desc, sig, ex);
                if (!"a".equals(name) || !"(IIF)V".equals(desc)) {
                    return mv;
                }
                return new MethodVisitor(Opcodes.ASM9, mv) {
                    @Override
                    public void visitMethodInsn(int opcode, String owner, String mName, String mDesc, boolean itf) {
                        if (opcode == Opcodes.INVOKEINTERFACE
                            && "aco".equals(owner)
                            && "b".equals(mName)
                            && "(I)Lml;".equals(mDesc)) {
                            pageCalls[0]++;
                            super.visitMethodInsn(
                                Opcodes.INVOKESTATIC,
                                "TranslatableFoolsBooks",
                                "getPageComponent",
                                "(Laco;I)Lml;",
                                false
                            );
                            return;
                        }
                        super.visitMethodInsn(opcode, owner, mName, mDesc, itf);
                    }
                };
            }
        }, 0);

        if (pageCalls[0] != 1) {
            throw new IllegalStateException(
                "Expected 1 aco.b(I)Lml; call in dqo.a(IIF)V; found " + pageCalls[0]
            );
        }
        return writer.toByteArray();
    }
}
