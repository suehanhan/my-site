const localtunnel = require("localtunnel");

localtunnel(3000, { host: "https://localtunnel.me" }, (err, tunnel) => {
  if (err) {
    console.error("❌ 分享失败：" + err.message);
    console.log("");
    console.log("请尝试其他方案：");
    console.log("  方案1: Pinggy (国内友好)");
    console.log("    在 PowerShell 执行:");
    console.log("    ssh -p 443 -R0:localhost:3000 a.pinggy.io");
    console.log("");
    console.log("  方案2: ngrok");
    console.log("    1. 下载 https://ngrok.com/download");
    console.log("    2. 运行 ngrok http 3000");
    console.log("");
    console.log("  方案3: 用手机的 USB 网络共享");
    console.log("    手机开热点 → 电脑连接 → 可能获得公网 IPv6");
    process.exit(1);
    return;
  }

  console.log("");
  console.log("============================================");
  console.log("  ✅ 公网分享链接已生成！");
  console.log("============================================");
  console.log("");
  console.log("  " + tunnel.url);
  console.log("");
  console.log("  将此链接发送给其他人，即可访问本系统。");
  console.log("  提示：首次访问可能需要等待几秒加载。");
  console.log("  关闭此窗口 = 关闭隧道。");
  console.log("============================================");
  console.log("");

  tunnel.on("close", () => {
    console.log("隧道已关闭");
    process.exit(0);
  });
});
