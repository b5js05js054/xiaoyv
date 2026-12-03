# Vector→xiaoyv 项目记忆（.bailan）

## 项目身份（2026-12-03 起）
- LSPosed 系 fork（上游 JingMatrix/Vector），Zygisk 模块 + ART hook 框架，LSPlant 底座
- 本轮已把框架自身指纹全量改名 xiaoyv：
  - 源码包 org.matrix.vector → org.xiaoyv（11 处源目录移动 + 26 个文件名改 + 331 文件内容替换）
  - 发行 applicationId org.matrix.xiaoyv.manager → org.xiaoyv.manager
  - 模块 id zygisk_vector → xiaoyv；数据目录 /data/adb/lspd → /data/adb/xiaoyv
  - 进程名 vectord → xiaoyvd；CLI nice-name → xiaoyv-cli；serial_vector → serial_xiaoyv
  - binder magic _VEC → _XYV（BridgeService.kt + FrameworkService.kt 两处 char-code 常量）
  - SELinux type xposed_file/xposed_data → xiaoyv_file/xiaoyv_data（sepolicy.rule + ManagerService.kt + Dex2OatServer.kt + FileSystem.kt + ConfigCache.kt 同步）
  - 资源 key vector_running_notification_* → xiaoyv_*（43 文件）；drawable ic_winged_victory→ic_xiaoyv_mark、ic_statue_monochrome→ic_xiaoyv_monochrome
  - C++ namespace vector::native → xiaoyv::native；logcat kPrefixTags 去掉 "LSPosed"sv
  - zip 产物 xiaoyv-v*-{Release,Debug}.zip（zygisk/build.gradle.kts + core.yml 同步）
  - module.prop author=xiaoyv，删除 updateJson 行；zygisk/update.json 字段置空
  - GitHubRepository OWNER="xiaoyv"（原 JingMatrix）；issue URL → xiaoyv.invalid 占位
  - Database.kt LSPosed 迁移措辞→legacy，备份文件名 modules_config_legacy.db
- 有意保留（白名单）：de.robv.android.xposed.*、XResources、XModule、xposed_init/native_init 资产契约、meta-data xposed*、libxposed、LSPlant 子模块、modules.lsposed.org 商店端点、CROWDIN_URL、NeoZygisk 链接、customize.sh 禁用 zygisk_lsposed 逻辑、cache/lsposed.apk 清理、Database 上游迁移逻辑、std::vector、<vector> drawable、.gitmodules URL、XposedHelpers.java 里 RinOrz/LSPosed 引用、docs/.expert-taskboards/.bailan 历史记录
- 已知功能降级：GitHub 更新/问题链接全部失效（OWNER/URL 是占位）——上架自建仓后回填
- 构建/真机未验证（本机无 Java21/SDK，子模块未初始化）；只做静态核验

## 未决
- tech-writer 文档改写（批3 尾），QA 静态审计（批4），变更记录落盘（批5）
# Xiaoyv 深化方案候选（v2 讨论稿）

- 背景：v2.2-3120 静态指纹改名完毕，Debug zip 可装可跑。主人提升级需求：脚本页面优化、脚本特征隐藏、隐藏功能、架构升级。
- 参考链：daemon.apk(7307KB) + manager.apk(23640KB) + 4 ABI native(dex2oat/liboat_hook/libzygisk) + xiaoyv.dex(4MB) + sepolicy+sha256 manifest。
- 已确认残留指纹（改名后仍在）：XiaoyvNative/XiaoyvZygiskBridge/XiaoyvService log tag、LSPlant/dobby 上游库 tag、serial_xiaoyv binder 名、/data/adb/xiaoyv 路径、xiaoyv.dex 注入、Xposed API(de.robv.*)、liboat_hook.so 名、customize.sh/service.sh/action.sh 里的模块逻辑、Magisk/KernelSU 宿主层本身。
