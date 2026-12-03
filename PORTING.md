# 8849 TANK 3 / LineageOS 20 适配记录

## 基线

- 产品：`lineage_TANK3-userdebug`，MT6895，Android 13。
- 厂商库：TANK3 Android 13 `TP1A.220624.014`。
- 本地原厂 dump：`/home/mmqm/android/DumprX/13`。
- 内核及模块：`device/oblue/TANK3-kernel` 中的预编译 GKI 5.10。
- 当前为 bring-up 配置，SELinux permissive。

## 2026-12-04 的改动

- 移除 `mtkpower@1.0` 的重复厂商库拷贝，显式安装源码生成的 vendor 变体。
- 补齐音频 HAL 需要的 6.0/7.0 接口、工具库、`libnbaio_mono` 和
  `libtinycompress`，以及显示库使用的 `libsensorndkbridge`。
- 安装旧版厂商库仍然链接的 `libhidltransport` / `libhwbinder`。
- 从同一 Android 13 dump 补入 32/64 位 `libaudiocustparam_vendor` 和
  `vendor.mediatek.hardware.mmagent@1.1`。
- 添加 MTK 扩展 HAL 的设备专用 framework compatibility matrix。
- 接入原厂 TrustKernel Gatekeeper 模块、Gatekeeper TA 和 `teed`，
  使用源码 Gatekeeper 服务及实现库。init 配置见 `init/init.trustkernel.rc`。
- 接入原厂 MTK Power 服务及调频配置，配合源码
  `android.hardware.power-service-mediatek` 和 `mtkpower@1.0/1.1/1.2` 接口。
  提取脚本将 Power 服务的 `android.hardware.power-V2-ndk_platform.so`
  依赖替换为当前源码生成的 `android.hardware.power-V2-ndk.so`。

## 构建

在源码根目录执行：

```sh
source build/envsetup.sh
lunch lineage_TANK3-userdebug
m bacon -j4
```

修改提取清单后重新生成厂商配置：

```sh
device/oblue/TANK3/setup-makefiles.sh
```

从原厂 dump 重新提取时使用 `extract-files.sh`，使 SONAME 和 DT_NEEDED
修补一并执行。

## 本地验证文件

源码根目录的 `out/` 中保存了本轮构建日志和检查报告：

- `tank3-kati-resume.log`、`tank3-package-resume.log`、`tank3-ninja-resume.log`。
- `tank3-vintf-precheck.log`：配置预检查，包含内核版本和配置检查。
- `tank3-vendor-dependency-audit.txt`：厂商库名依赖检查。
- `tank3-vendor-symbol-audit.txt`：214 个厂商 ELF 文件的强符号依赖检查。
  此检查不完整模拟 Android linker namespace 和符号版本，仍需真机验证。

当前工具沙箱不支持 Soong UI 使用的本地 socket。本轮用
`python3 out/tank3-resume.py` 调用已有 Soong 输出对应的 Kati/Ninja，
缓存及临时目录设在工作区。这个本地脚本不重新生成 Soong 图；修改
`Android.bp`、Soong 配置或新增 Soong 模块后，必须先执行正常 Soong 构建。

## 后续工作

- 2026-12-04 真机反馈：可进入 Lineage Recovery，刷入 OTA 后系统无法启动。
  尚未取得失败启动的日志，不能由编译结果推断硬件功能正常。
- 当前执行环境无法访问 USB，且 ADB server 的本地 socket 被沙箱阻止。
  已准备本地采集脚本 `out/tank3-debug/collect-recovery.sh`，需在宿主机终端
  执行以保存 pstore、Recovery、分区、槽位和可读取的更新日志。
- 接入 KeyMint / Keymaster 并验证现有 FBE、metadata encryption 配置。
  当前 fstab 已启用 FBE，缺少密钥服务是待核实的启动阻塞点，尚不能确认为根因。
- 继续适配 Wi-Fi、蓝牙控制器、基带/RIL、传感器、相机、指纹等服务。
- 验证 Gatekeeper 与 TEE、Power 服务、音频播放/录音/通话、显示合成。
- 收集真机日志后补齐 SELinux 策略，退出 permissive bring-up 状态。
