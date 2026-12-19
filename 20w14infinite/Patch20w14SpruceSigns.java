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
 * Patches the original 20w14infinite client sign renderer (ecy.class).
 *
 * The invokevirtual ccq.a(int, Function) is replaced with a static call
 * having the same operand-stack shape. The helper performs the original
 * lookup first and substitutes only the rendered String for the two
 * configured spruce signs.
 */
public final class Patch20w14SpruceSigns {
    private static final String RENDER_METHOD =
        "(Lccq;FLdgp;Lear;II)V";

    private static final String ORIGINAL_CALL =
        "(ILjava/util/function/Function;)Ljava/lang/String;";

    private static final String HELPER_CALL =
        "(Lccq;ILjava/util/function/Function;)Ljava/lang/String;";

    private Patch20w14SpruceSigns() {
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 2) {
            throw new IllegalArgumentException(
                "Usage: Patch20w14SpruceSigns <client.jar> <output-ecy.class>"
            );
        }

        byte[] original;
        try (JarFile jar = new JarFile(args[0])) {
            JarEntry entry = jar.getJarEntry("ecy.class");
            if (entry == null) {
                throw new IllegalStateException(
                    "ecy.class was not found in the original client JAR"
                );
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

        final int[] methodMatches = new int[1];
        final int[] callMatches = new int[1];

        ClassReader reader = new ClassReader(original);
        ClassWriter writer = new ClassWriter(reader, ClassWriter.COMPUTE_MAXS);

        ClassVisitor visitor = new ClassVisitor(Opcodes.ASM9, writer) {
            @Override
            public MethodVisitor visitMethod(
                int access,
                String name,
                String descriptor,
                String signature,
                String[] exceptions
            ) {
                MethodVisitor delegate = super.visitMethod(
                    access, name, descriptor, signature, exceptions
                );

                if (!"a".equals(name) || !RENDER_METHOD.equals(descriptor)) {
                    return delegate;
                }

                methodMatches[0]++;

                return new MethodVisitor(Opcodes.ASM9, delegate) {
                    @Override
                    public void visitMethodInsn(
                        int opcode,
                        String owner,
                        String methodName,
                        String methodDescriptor,
                        boolean isInterface
                    ) {
                        if (opcode == Opcodes.INVOKEVIRTUAL
                            && "ccq".equals(owner)
                            && "a".equals(methodName)
                            && ORIGINAL_CALL.equals(methodDescriptor)) {

                            callMatches[0]++;

                            super.visitMethodInsn(
                                Opcodes.INVOKESTATIC,
                                "TranslatableFoolsSpruceSigns",
                                "getLine",
                                HELPER_CALL,
                                false
                            );
                            return;
                        }

                        super.visitMethodInsn(
                            opcode, owner, methodName, methodDescriptor, isInterface
                        );
                    }
                };
            }
        };

        reader.accept(visitor, 0);

        if (methodMatches[0] != 1) {
            throw new IllegalStateException(
                "Expected exactly one ecy.a" + RENDER_METHOD
                + " method; found " + methodMatches[0]
            );
        }

        if (callMatches[0] != 1) {
            throw new IllegalStateException(
                "Expected exactly one ccq.a" + ORIGINAL_CALL
                + " call in the sign renderer; found " + callMatches[0]
            );
        }

        Files.write(Paths.get(args[1]), writer.toByteArray());
        System.out.println(
            "Patched CLIENT ecy.a(ccq, float, dgp, ear, int, int) successfully."
        );
    }
}
