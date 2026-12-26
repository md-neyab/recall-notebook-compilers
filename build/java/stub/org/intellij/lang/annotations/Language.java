package org.intellij.lang.annotations; public @interface Language { String value(); String prefix() default ""; String suffix() default ""; }
