#include "core/native_api.h"
#include "jni/jni_bridge.h"
#include "jni/jni_hooks.h"

namespace xiaoyv::native::jni {
XIAOYV_DEF_NATIVE_METHOD(void, NativeAPI, recordNativeEntrypoint, jstring jstr) {
    lsplant::JUTFString str(env, jstr);
    xiaoyv::native::RegisterNativeLib(str);
}

static JNINativeMethod gMethods[] = {
    XIAOYV_NATIVE_METHOD(NativeAPI, recordNativeEntrypoint, "(Ljava/lang/String;)V")};

void RegisterNativeApiBridge(JNIEnv *env) { REGISTER_XIAOYV_NATIVE_METHODS(NativeAPI); }

}  // namespace xiaoyv::native::jni
