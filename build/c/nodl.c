/* WebAssembly has no shared libraries: LLVM's calls for them always fail. */
void *dlopen(const char *name, int mode) { (void)name; (void)mode; return 0; }
char *dlerror(void) { return "no shared libraries"; }
int dlclose(void *lib) { (void)lib; return 0; }
void *dlsym(void *lib, const char *name) { (void)lib; (void)name; return 0; }
int dladdr(const void *at, void *info) { (void)at; (void)info; return 0; }
