# xiaoyv 指纹清除改造记录（2026-12-03）

## 目的
把 fork 自身的可识别指纹从源码、安装脚本、资源、CI、文档中清除，使仓库与产物不再携带 Vector/LSPosed/org.matrix.vector 等标识；保留 Xposed 兼容层与真实上游功能引用。

## 批准参数（本会话确认）
- 命名：org.xiaoyv（源码 namespace/包）、模块 id=xiaoyv、数据目录 /data/adb/xiaoyv
- 发行 applicationId org.xiaoyv.manager（放弃 org.matrix.* 全部 matrix 痕迹）
- /data/adb/lspd 旧数据不迁移直接换
- 保留 Xposed 兼容层（de.robv.android.xposed、xposed* meta-data 契约）
- 验收只做静态核验，构建/真机留给主人

## 已改名项（映射表）
| 旧 | 新 |
|---|---|
| org.matrix.vector.* | org.xiaoyv.* |
| org.matrix.xiaoyv.manager | org.xiaoyv.manager |
| Vector*/vector/VECTOR 标识符 | Xiaoyv*/xiaoyv/XIAOYV |
| C++ namespace vector::native | xiaoyv::native |
| _VEC binder magic | _XYV（ipc_bridge.cpp + BridgeService.kt + FrameworkService.kt 三处同值） |
| serial_vector 服务名 | serial_xiaoyv |
| zygisk_vector 模块 id | xiaoyv |
| /data/adb/lspd | /data/adb/xiaoyv |
| vectord 进程 nice-name | xiaoyvd |
| xiaoyv-cli | （CLI nice-name） |
| xposed_file/xposed_data SELinux type | xiaoyv_file/xiaoyv_data |
| vector.dex 注入 dex | xiaoyv.dex |
| vector_running_notification_* 资源 key | xiaoyv_running_notification_* |
| ic_winged_victory / ic_statue_monochrome | ic_xiaoyv_mark / ic_xiaoyv_monochrome |
| Vector-v*-*.zip | xiaoyv-v*-*.zip |
| XIAOYV_BUILD_REPOSITORY/COMMIT | （CI env，与 gradle 读取端同名） |
| GitHubRepository OWNER "JingMatrix" | "xiaoyv" |
| module.prop author/updateJson | xiaoyv / 已删除 updateJson 行 |
| modules_config_lsposed.db 备份名 | modules_config_legacy.db |
| kPrefixTags "LSPosed"sv | 已移除（保留 Xiaoyv/dex2oat/zygisk） |

## 有意保留（白名单，勿当残留）
- de.robv.android.xposed.*、XResources、XModule、XposedInit 等兼容 API 层
- assets/xposed_init、assets/native_init、META-INF/xposed/native_init.list 模块契约
- 模块 meta-data xposed*（模块生态约定）
- libxposed、LSPlant、各 external/ 子模块内部
- modules.lsposed.org / backup.modules.lsposed.org 商店端点（真实服务）
- crowdin.com/project/lsposed_jingmatrix（真实翻译项目）
- github.com/JingMatrix/NeoZygisk（推荐 Zygisk 依赖链接）
- customize.sh 的 zygisk_lsposed 禁用逻辑与 "LSPosed installation detected"（针对真上游）
- ParasiticManagerHooker 的 cache/lsposed.apk 删除（清上游残留）
- Database.kt 的上游数据库迁移路径（功能保留，措辞改 legacy）
- StackTraceModel.kt 的 "org.lsposed" 日志过滤前缀（滤上游帧）
- XposedHelpers.java 的 RinOrz/LSPosed javadoc 引用
- .gitmodules 上游 URL（克隆必需）
- std::vector / #include <vector> / <vector> drawable XML 元素（语言/平台词汇）
- docs/、.expert-taskboards/、.bailan/、archive/ 中的历史记录
- xposed_module_updated_notification_* 资源 key（xposed 兼容层命名，非 fork 指纹）

## 已知功能降级
- GitHub 更新检查、issue 链接、Crowdin 之外的仓库链全部指向占位（xiaoyv.invalid / github.com/xiaoyv/xiaoyv / OWNER=xiaoyv），上架自建仓后须回填
- update.json 字段已置空，无 OTA

## 验证
- 全部契约一致性（AIDL/JNI/manifest/gradle/脚本/sepolicy/obfuscation/transaction magic）静态核对通过
- 独立 QA 审计：A/B 全过；C 曾报 2 处 FAIL（ic_launcher monochrome 引用、core.yml VECTOR_BUILD_* 环境变量名），均已修复
- 未验证：Gradle 构建（本机无 Java21/SDK）、真机安装、子模块初始化

## 回退边界
git 工作树未 commit；回退即 git checkout + 删除 ?? 新路径；不会产生数据迁移（本 fork 首装即新名）

## 构建验证（2026-12-03，Debug）
- 环境：jdk-21 @ C:\Program Files\Java\jdk-21、Android SDK @ C:\Android\Sdk（platform-37.2/build-tools-37.0.0/ndk-30.0.16248370/cmake-3.22.1）
- 非 ASCII 路径：构建在 C:\xiaoyv-build\Vector（git working tree 的 robocopy 副本）跑通；E:\xp框架\Vector 原路径被 AGP 拒绝（android.overridePathCheck 未启用，改走 ASCII 副本）
- 构建过程暴露并修复的改名 bug（已对双树同步修复）：
  1. androidx.compose.ui.graphics.vector.ImageVector 被误改为 xiaoyv.ImageXiaoyv（15 处，manager+manager-ui）
  2. androidx.compose.animation.core.VectorConverter 被误改为 XiaoyvConverter（FloatingPanelNav）
  3. Icon() 命名参数 imageVector 被误改为 imageXiaoyv（3 处）
  4. Kotlin '-DNAME=\"v\"' 传参到 ninja 时内层引号被 CMake 吃掉：改为 -DNAME=v + config.h/module.cpp 用 XV_STR() 字符串化宏（VERSION_NAME/MANAGER_PACKAGE_NAME/INJECTED_PACKAGE_NAME 三处）
- 产物：zygisk/release/xiaoyv-v2.2-3120-Debug.zip（33.38 MB），内容核验：module.prop+framework/xiaoyv.dex+daemon.apk+manager.apk+4 ABI dex2oat/liboat_hook.so/libzygisk.so+sepolicy+sha256 清单齐
- 未验证：manager.apk 真机安装/激活、daemon 启动、hook 生效——需要真机

## A+B 深化（2026-12-03 第二轮）
- A 档脚本整容：customize.sh 加 ASCII logo + API 显示 + 安装完成提示；action.sh 改成实时诊断卡片（daemon/service/module/selinux/最后注入/cli 提示）再拉管理器；service.sh 加守护循环（监视 pid + 日志轮转 daemon.log.[1-3] + 一次自动重启）；uninstall.sh 加 manager 数据目录清理；zygisk/module/README（无 .md）写运行时布局与诊断用法；update.json 填 GitHub release 模板占位（github.com/xiaoyv/xiaoyv，等真仓库后替换 URL）
- B 档特征藏拙：
  * sepolicy.rule 的 xiaoyv_file/xiaoyv_data → x_cx_file/x_cx_data，同步 daemon 的 Dex2OatServer.kt/ConfigCache.kt/FileSystem.kt/ManagerService.kt 里的 u:object_r 引用与 customize.sh 的 set_perm_recursive 上下文
  * framework/xiaoyv.dex → framework/core.dex，同步 zygisk/build.gradle.kts 的 rename()、daemon/FileSystem.kt 的加载路径、customize.sh/action.sh 的文件名
  * module.prop name=xiaoyv → name=CoreMod（id 保持 xiaoyv，Magisk/KernelSU 界面显示名弱化）
  * native LOG_TAG：XiaoyvNative→PDI、XiaoyvNativeDaemon→SvcX、XiaoyvDex2Oat→DexHook（native/include/common/logging.h、daemon/src/main/jni/logging.h、dex2oat/src/main/cpp/include/logging.h）
  * Kotlin TAG 常量 30 处从 "Xiaoyv*" 改成短缩写（BridgeService→ZBK、XiaoyvService→Svc 等），类名与 JNI 签名不动；log 消息字符串里 "Xiaoyv ..." 一律去前缀改中性描述
- 未做：/data/adb/xiaoyv 路径、serial_xiaoyv binder 名、daemon 包名 org.xiaoyv.manager、liboat_hook/libzygisk.so 名——这些是运行时契约/路径，藏起来要动 daemon 内部逻辑，归 C 档
- 结果：xiaoyv-v2.2-3120-Debug.zip 33.39MB（同 hash 重生成），framework/core.dex 4MB、daemon.apk 8.3MB、manager.apk 23.6MB、4 ABI native 齐
- 未验证：真机刷入、daemon 起来、logcat tag 是否真的换成缩写——需要真机
