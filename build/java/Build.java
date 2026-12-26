import java.io.File; import java.util.*; import org.teavm.tooling.*; import org.teavm.vm.*;
public class Build { public static void main(String[] a) throws Exception {
  var t = new TeaVMTool(); t.setTargetType(TeaVMTargetType.WEBASSEMBLY_GC); t.setTargetDirectory(new File(a[0])); t.setTargetFileName("compiler.wasm");
  t.setMainClass("org.teavm.javac.CompilerLib"); t.setObfuscated(!Boolean.getBoolean("plain")); t.setStrict(false); t.setDebugInformationGenerated(false);
  t.setOptimizationLevel(TeaVMOptimizationLevel.valueOf(a[1]));
  var cp = new ArrayList<File>(); for (var p : System.getProperty("app").split(":")) if (!p.isEmpty()) cp.add(new File(p)); t.setClassPath(cp);
  t.setClassLoader(Build.class.getClassLoader()); t.setLog(new ConsoleTeaVMToolLog(false));
  t.generate(); TeaVMProblemRenderer.describeProblems(t.getDependencyInfo().getCallGraph(), t.getProblemProvider(), new ConsoleTeaVMToolLog(false));
} }
