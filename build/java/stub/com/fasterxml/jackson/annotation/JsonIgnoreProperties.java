package com.fasterxml.jackson.annotation; public @interface JsonIgnoreProperties { String[] value() default {}; boolean ignoreUnknown() default false; }
