import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.util.jar.JarEntry;
import java.util.jar.JarFile;
import java.nio.file.Files;
import java.nio.file.Paths;
import org.objectweb.asm.ClassReader;
import org.objectweb.asm.ClassVisitor;
import org.objectweb.asm.ClassWriter;
import org.objectweb.asm.MethodVisitor;
import org.objectweb.asm.Opcodes;

/** Redirects only the client entity-label rendering call in eff.a(...). */
public final class Patch20w14IsolationNames {
    public static void main(String[] args) throws Exception {
        if (args.length != 2) throw new IllegalArgumentException("Usage: Patch20w14IsolationNames <client.jar> <output-eff.class>");
        byte[] original;
        try (JarFile jar = new JarFile(args[0])) {
            JarEntry entry = jar.getJarEntry("eff.class");
            if (entry == null) throw new IllegalStateException("eff.class not found in client JAR");
            try (InputStream in = jar.getInputStream(entry); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
                byte[] buffer = new byte[8192]; int read;
                while ((read = in.read(buffer)) != -1) out.write(buffer, 0, read);
                original = out.toByteArray();
            }
        }
        final int[] methods = {0};
        final int[] replacements = {0};
        ClassReader reader = new ClassReader(original);
        ClassWriter writer = new ClassWriter(reader, ClassWriter.COMPUTE_MAXS);
        reader.accept(new ClassVisitor(Opcodes.ASM9, writer) {
            @Override public MethodVisitor visitMethod(int access, String name, String desc, String signature, String[] exceptions) {
                MethodVisitor mv = super.visitMethod(access, name, desc, signature, exceptions);
                if (!"a".equals(name) || !"(Lanb;FFLdgp;Lear;I)V".equals(desc)) return mv;
                methods[0]++;
                return new MethodVisitor(Opcodes.ASM9, mv) {
                    private boolean skipMlGetString;
                    @Override public void visitMethodInsn(int opcode, String owner, String method, String descriptor, boolean isInterface) {
                        if (skipMlGetString && "ml".equals(owner) && "e".equals(method) && "()Ljava/lang/String;".equals(descriptor)) {
                            skipMlGetString = false;
                            replacements[0]++;
                            return;
                        }
                        if ("anb".equals(owner) && "d".equals(method) && "()Lml;".equals(descriptor)) {
                            super.visitMethodInsn(Opcodes.INVOKESTATIC, "TranslatableFoolsIsolationNames", "getDisplayName", "(Lanb;)Ljava/lang/String;", false);
                            skipMlGetString = true;
                            return;
                        }
                        super.visitMethodInsn(opcode, owner, method, descriptor, isInterface);
                    }
                };
            }
        }, 0);
        if (methods[0] != 1 || replacements[0] != 1) {
            throw new IllegalStateException("Expected one entity label call in eff.a; methods=" + methods[0] + ", replaced=" + replacements[0]);
        }
        Files.write(Paths.get(args[1]), writer.toByteArray());
        System.out.println("Patched eff.class: entity names are substituted only while rendered on the client.");
    }
}
