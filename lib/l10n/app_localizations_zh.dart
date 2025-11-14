// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get helloWorld => '你好世界！';

  @override
  String get devices => '设备';

  @override
  String get activities => '活动';

  @override
  String get account => '账户';

  @override
  String get home => '主页';

  @override
  String get confirmBtn => '确认';

  @override
  String get continueBtn => '继续';

  @override
  String get cancelBtn => '取消';

  @override
  String get addADevice => '添加设备';

  @override
  String get addDeviceDescription => '输入设备配对码以添加设备。';

  @override
  String get notVerified => '未验证';

  @override
  String get refresh => '刷新';

  @override
  String get dismiss => '关闭';

  @override
  String get resendEmail => '重新发送邮件';

  @override
  String get emailResent => '电子邮件验证链接已重新发送。';

  @override
  String get emailResentError => '无法发送电子邮件验证链接。';

  @override
  String get verifyEmail => '请验证您的电子邮件地址';

  @override
  String get verifyEmailDescription =>
      '我们已向您发送了一封包含验证链接的电子邮件。请点击邮件中的链接以验证您的电子邮件地址。';

  @override
  String get signInContinue => '登录以继续';

  @override
  String get continueWithEmail => '使用电子邮件继续';

  @override
  String get continueWithGoogle => '使用 Google 继续';

  @override
  String get continueWithApple => '使用 Apple 继续';

  @override
  String get addADevicefromOTP => '通过 OTP 码添加设备';

  @override
  String get addADevicefromQR => '通过 QR 码添加设备';

  @override
  String get addADevicefromQRDescription => '扫描设备 QR 码以添加设备。';

  @override
  String get chooseConnectionMethod => '选择连接方式';

  @override
  String get setupWithWifi => '使用 Wi-Fi 设置';

  @override
  String get pleaseWait => '请稍候...';

  @override
  String get userNotVerified => '用户未验证';

  @override
  String get signInOrVerifyToContinue => '请登录或验证您的账户以继续。';

  @override
  String get deviceNotFound => '未找到设备';

  @override
  String get devicePairNotExist => '您尝试配对的设备不存在。';

  @override
  String get closeBtn => '关闭';

  @override
  String get error => '错误';

  @override
  String get unableToFetchDevice => '无法获取设备状态。请检查您的权限并重试。';

  @override
  String get deviceAlreadyPaired => '设备已与其他用户配对';

  @override
  String get pairWithNewDevice => '与新的 Lumisafe 设备配对';

  @override
  String get deviceAlreadyPairedDescription =>
      '此设备已与其他用户配对。要继续，请联系当前所有者解除配对。\n\n如果您是所有者，请导航至 设备 > [设备 ID] > 设置 > 删除 以解除配对。如需帮助或认为这是错误，请通过 support@lumisafe.app 联系支持。';

  @override
  String get deviceID => '设备 ID';

  @override
  String get deviceName => '设备名称';

  @override
  String get location => '位置';

  @override
  String get addNewLocation => '添加新位置';

  @override
  String get locationName => '位置名称';

  @override
  String locationHasBeenAdded(String locationName) {
    return '位置 $locationName 已添加。';
  }

  @override
  String locationAlreadyExist(String locationName) {
    return '位置 $locationName 已存在。';
  }

  @override
  String get addBtn => '添加';

  @override
  String get failedToPairDevice => '设备配对失败。请检查您的权限并重试。';

  @override
  String get chooseConnectionMethodForDevice => '为设备选择连接方式';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get ethernet => '以太网';

  @override
  String get deviceWillUseWiFi => '设备将使用 Wi-Fi 连接到网络。适用于尚未连接到网络的设备。';

  @override
  String get deviceWillUseEthernet => '设备将使用以太网连接到网络。适用于已通过以太网连接的设备。';

  @override
  String get enterOneTimeCode => '输入一次性代码';

  @override
  String get enterDeviceID => '输入设备 ID';

  @override
  String get or => '或';

  @override
  String get name => '名称';

  @override
  String get status => '状态';

  @override
  String get uptime => '运行时间';

  @override
  String get recentActivities => '最近活动';

  @override
  String get noDevicesFound => '未找到设备';

  @override
  String get unnamedDevice => '未命名设备';

  @override
  String get active => '活动';

  @override
  String get inactive => '非活动';

  @override
  String get unknownLocation => '未知位置';

  @override
  String get welcomeToLumisafe => '欢迎来到 Lumisafe';

  @override
  String get signinToView => '登录以查看您的设备和活动。';

  @override
  String get signin => '登录';

  @override
  String get alreadySignedIn => '已登录';

  @override
  String get alreadySignedInDesc => '您已使用您的 Lumisafe 账户登录。';
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');

  @override
  String get helloWorld => '你好世界！';

  @override
  String get devices => '设备';

  @override
  String get activities => '活动';

  @override
  String get account => '账户';

  @override
  String get home => '主页';

  @override
  String get confirmBtn => '确认';

  @override
  String get continueBtn => '继续';

  @override
  String get cancelBtn => '取消';

  @override
  String get addADevice => '添加设备';

  @override
  String get addDeviceDescription => '输入设备配对码以添加设备。';

  @override
  String get notVerified => '未验证';

  @override
  String get refresh => '刷新';

  @override
  String get dismiss => '关闭';

  @override
  String get resendEmail => '重新发送邮件';

  @override
  String get emailResent => '电子邮件验证链接已重新发送。';

  @override
  String get emailResentError => '无法发送电子邮件验证链接。';

  @override
  String get verifyEmail => '请验证您的电子邮件地址';

  @override
  String get verifyEmailDescription =>
      '我们已向您发送了一封包含验证链接的电子邮件。请点击邮件中的链接以验证您的电子邮件地址。';

  @override
  String get signInContinue => '登录以继续';

  @override
  String get continueWithEmail => '使用电子邮件继续';

  @override
  String get continueWithGoogle => '使用 Google 继续';

  @override
  String get continueWithApple => '使用 Apple 继续';

  @override
  String get addADevicefromOTP => '通过 OTP 码添加设备';

  @override
  String get addADevicefromQR => '通过 QR 码添加设备';

  @override
  String get addADevicefromQRDescription => '扫描设备 QR 码以添加设备。';

  @override
  String get chooseConnectionMethod => '选择连接方式';

  @override
  String get setupWithWifi => '使用 Wi-Fi 设置';

  @override
  String get pleaseWait => '请稍候...';

  @override
  String get userNotVerified => '用户未验证';

  @override
  String get signInOrVerifyToContinue => '请登录或验证您的账户以继续。';

  @override
  String get deviceNotFound => '未找到设备';

  @override
  String get devicePairNotExist => '您尝试配对的设备不存在。';

  @override
  String get closeBtn => '关闭';

  @override
  String get error => '错误';

  @override
  String get unableToFetchDevice => '无法获取设备状态。请检查您的权限并重试。';

  @override
  String get deviceAlreadyPaired => '设备已与其他用户配对';

  @override
  String get pairWithNewDevice => '与新的 Lumisafe 设备配对';

  @override
  String get deviceAlreadyPairedDescription =>
      '此设备已与其他用户配对。要继续，请联系当前所有者解除配对。\n\n如果您是所有者，请导航至 设备 > [设备 ID] > 设置 > 删除 以解除配对。如需帮助或认为这是错误，请通过 support@lumisafe.app 联系支持。';

  @override
  String get deviceID => '设备 ID';

  @override
  String get deviceName => '设备名称';

  @override
  String get location => '位置';

  @override
  String get addNewLocation => '添加新位置';

  @override
  String get locationName => '位置名称';

  @override
  String locationHasBeenAdded(String locationName) {
    return '位置 $locationName 已添加。';
  }

  @override
  String locationAlreadyExist(String locationName) {
    return '位置 $locationName 已存在。';
  }

  @override
  String get addBtn => '添加';

  @override
  String get failedToPairDevice => '设备配对失败。请检查您的权限并重试。';

  @override
  String get chooseConnectionMethodForDevice => '为设备选择连接方式';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get ethernet => '以太网';

  @override
  String get deviceWillUseWiFi => '设备将使用 Wi-Fi 连接到网络。适用于尚未连接到网络的设备。';

  @override
  String get deviceWillUseEthernet => '设备将使用以太网连接到网络。适用于已通过以太网连接的设备。';

  @override
  String get enterOneTimeCode => '输入一次性代码';

  @override
  String get enterDeviceID => '输入设备 ID';

  @override
  String get or => '或';

  @override
  String get name => '名称';

  @override
  String get status => '状态';

  @override
  String get uptime => '运行时间';

  @override
  String get recentActivities => '最近活动';

  @override
  String get noDevicesFound => '未找到设备';

  @override
  String get unnamedDevice => '未命名设备';

  @override
  String get active => '活动';

  @override
  String get inactive => '非活动';

  @override
  String get unknownLocation => '未知位置';

  @override
  String get welcomeToLumisafe => '欢迎来到 Lumisafe';

  @override
  String get signinToView => '登录以查看您的设备和活动。';

  @override
  String get signin => '登录';

  @override
  String get alreadySignedIn => '已登录';

  @override
  String get alreadySignedInDesc => '您已使用您的 Lumisafe 账户登录。';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get helloWorld => '你好世界！';

  @override
  String get devices => '裝置';

  @override
  String get activities => '活動';

  @override
  String get account => '帳戶';

  @override
  String get home => '首頁';

  @override
  String get confirmBtn => '確認';

  @override
  String get continueBtn => '繼續';

  @override
  String get cancelBtn => '取消';

  @override
  String get addADevice => '新增裝置';

  @override
  String get addDeviceDescription => '輸入裝置配對碼以新增裝置。';

  @override
  String get notVerified => '未驗證';

  @override
  String get refresh => '重新整理';

  @override
  String get dismiss => '關閉';

  @override
  String get resendEmail => '重新傳送電子郵件';

  @override
  String get emailResent => '電子郵件驗證連結已重新傳送。';

  @override
  String get emailResentError => '無法傳送電子郵件驗證連結。';

  @override
  String get verifyEmail => '請驗證您的電子郵件地址';

  @override
  String get verifyEmailDescription =>
      '我們已向您傳送一封包含驗證連結的電子郵件。請點擊郵件中的連結以驗證您的電子郵件地址。';

  @override
  String get signInContinue => '登入以繼續';

  @override
  String get continueWithEmail => '使用電子郵件繼續';

  @override
  String get continueWithGoogle => '使用 Google 繼續';

  @override
  String get continueWithApple => '使用 Apple 繼續';

  @override
  String get addADevicefromOTP => '透過 OTP 碼新增裝置';

  @override
  String get addADevicefromQR => '透過 QR 碼新增裝置';

  @override
  String get addADevicefromQRDescription => '掃描裝置 QR 碼以新增裝置。';

  @override
  String get chooseConnectionMethod => '選擇連線方式';

  @override
  String get setupWithWifi => '使用 Wi-Fi 設定';

  @override
  String get pleaseWait => '請稍候...';

  @override
  String get userNotVerified => '使用者未驗證';

  @override
  String get signInOrVerifyToContinue => '請登入或驗證您的帳戶以繼續。';

  @override
  String get deviceNotFound => '找不到裝置';

  @override
  String get devicePairNotExist => '您嘗試配對的裝置不存在。';

  @override
  String get closeBtn => '關閉';

  @override
  String get error => '錯誤';

  @override
  String get unableToFetchDevice => '無法擷取裝置狀態。請檢查您的權限並重試。';

  @override
  String get deviceAlreadyPaired => '裝置已與其他使用者配對';

  @override
  String get pairWithNewDevice => '與新的 Lumisafe 裝置配對';

  @override
  String get deviceAlreadyPairedDescription =>
      '此裝置已與其他使用者配對。要繼續，請聯絡目前擁有者解除配對。\n\n如果您是擁有者，請導覽至 裝置 > [裝置 ID] > 設定 > 刪除 以解除配對。如需協助或認為這是錯誤，請透過 support@lumisafe.app 聯絡支援。';

  @override
  String get deviceID => '裝置 ID';

  @override
  String get deviceName => '裝置名稱';

  @override
  String get location => '位置';

  @override
  String get addNewLocation => '新增位置';

  @override
  String get locationName => '位置名稱';

  @override
  String locationHasBeenAdded(String locationName) {
    return '位置 $locationName 已新增。';
  }

  @override
  String locationAlreadyExist(String locationName) {
    return '位置 $locationName 已存在。';
  }

  @override
  String get addBtn => '新增';

  @override
  String get failedToPairDevice => '裝置配對失敗。請檢查您的權限並重試。';

  @override
  String get chooseConnectionMethodForDevice => '為裝置選擇連線方式';

  @override
  String get wifi => 'Wi-Fi';

  @override
  String get ethernet => '乙太網路';

  @override
  String get deviceWillUseWiFi => '裝置將使用 Wi-Fi 連接到網路。適用於尚未連接到網路的裝置。';

  @override
  String get deviceWillUseEthernet => '裝置將使用乙太網路連接到網路。適用於已透過乙太網路連接的裝置。';

  @override
  String get enterOneTimeCode => '輸入一次性代碼';

  @override
  String get enterDeviceID => '輸入裝置 ID';

  @override
  String get or => '或';

  @override
  String get name => '名稱';

  @override
  String get status => '狀態';

  @override
  String get uptime => '運作時間';

  @override
  String get recentActivities => '最近活動';

  @override
  String get noDevicesFound => '找不到裝置';

  @override
  String get unnamedDevice => '未命名裝置';

  @override
  String get active => '活躍';

  @override
  String get inactive => '非活躍';

  @override
  String get unknownLocation => '未知位置';

  @override
  String get welcomeToLumisafe => '歡迎來到 Lumisafe';

  @override
  String get signinToView => '登入以檢視您的裝置和活動。';

  @override
  String get signin => '登入';

  @override
  String get alreadySignedIn => '已登入';

  @override
  String get alreadySignedInDesc => '您已使用您的 Lumisafe 帳戶登入。';
}
