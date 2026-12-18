--- spork/cc.janet.orig	2026-12-18 16:47:31 UTC
+++ spork/cc.janet
@@ -78,7 +78,7 @@
               (try (path/join (sh/self-exe) ".." "..") ([_e] nil))
               (dyn *syspath*)
               "/usr/"
-              "/usr/local"
+              "%%PREFIX%%"
               "/"]
     (when test
       (def headercheck (path/join test "include" "janet.h"))
