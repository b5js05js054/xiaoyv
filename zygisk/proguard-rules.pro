-keepclasseswithmembers class org.xiaoyv.core.Main {
    public static void forkCommon(boolean, boolean, java.lang.String, java.lang.String, android.os.IBinder);
}
-keepclasseswithmembers,includedescriptorclasses class * {
    native <methods>;
}
-keepclasseswithmembers class org.xiaoyv.service.BridgeService {
    public static boolean *(android.os.IBinder, int, long, long, int);
}
-repackageclasses
-allowaccessmodification
