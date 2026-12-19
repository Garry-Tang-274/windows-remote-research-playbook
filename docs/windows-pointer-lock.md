# 鼠标只能在一小块区域里移动 / When the cursor hits an invisible wall

一次 Windows 上的网页游戏截图测试中，鼠标只能在 1440 × 900 的矩形内移动。前台应用碰巧盖在上面，但那个尺寸正好是后台 Chromium 的测试视口。另一次用空白页单独测试，画布请求指针锁定时也出现了相同的限制。

During a browser game capture on Windows, the pointer stopped at the edges of a 1440 × 900 rectangle. Another app was in front, but those dimensions matched the background Chromium viewport. A separate blank page requesting pointer lock on a canvas reproduced the confinement.

## 先量范围 / Measure the bounds first

在发生问题的 Windows 桌面上，从仓库根目录运行下方 PowerShell 脚本。它只读当前会话的光标范围和虚拟桌面边界，不取窗口标题，不移动鼠标，无需管理员权限。关闭 PowerShell 即可卸载本次加载的辅助类型。

Run this PowerShell script from the repository root on the affected Windows desktop. It reads the session’s cursor and virtual desktop rectangles. It does not collect window titles or move the pointer. No administrator rights are required. Closing PowerShell unloads the helper type.

```powershell
.\scripts\check_cursor_bounds.ps1
```

两个矩形都是左、上、右、下四个坐标，副屏在左侧时可以有负数。`MatchesDesktop = False` 只说明这次读数不同。多屏缩放、远程桌面重连和切换焦点都可能影响比较。相等也不能排除刚刚结束的短暂限制。

Each rectangle lists left, top, right and bottom. A monitor to the left can give negative values. `MatchesDesktop = False` reports a difference, not its cause. Mixed scaling, a remote desktop reconnect or a focus change can affect comparisons. Equal bounds cannot rule out a restriction that just ended.

## 用正在跑的测试做对照 / Compare against the running test

1. 记下脚本读数、正在运行的测试和视口尺寸。不要为了复现，在工作的电脑上主动锁定鼠标。<br>
   Record the bounds, active test and viewport size. Avoid deliberately requesting a lock on a desktop that someone is using.
2. 只结束自己启动的那次测试，按原方式再读一次。如果范围随之恢复，优先检查那次测试是否调用了 `requestPointerLock()`。不要把所有浏览器进程一起关掉。<br>
   Stop just the test you started and measure again. If the range recovers, check that test for `requestPointerLock()`. Leave unrelated browser processes running.
3. 只需要画面时，在**独立测试上下文**中、第一次打开页面之前，用下方写法模拟画布不支持指针锁。示例使用 Playwright 的 Python 同步接口，适用于检查过该特性是否存在的页面。<br>
   For capture only, make canvas pointer lock unavailable **in an isolated test context** before the first navigation. This Python Playwright example is for pages that check support before calling the method.

```python
context = browser.new_context(viewport={"width": 1440, "height": 900})
try:
    context.add_init_script("""
        Object.defineProperty(HTMLCanvasElement.prototype, 'requestPointerLock', {
            value: undefined, configurable: true
        });
    """)
    page = context.new_page()
    page.goto(test_url)
    # Run the windowed capture here.
finally:
    context.close()
```

这段设置只影响该上下文，不用管理员权限，关闭后失效。原测试改用窗口模式后，96 秒内完成 9 次截图，桌面范围保持正常。它能验证画面、暂停和恢复；原生鼠标输入仍要在独立环境另测。若范围一直正常，先看显示器排列和远程会话，别把所有光标问题都归到浏览器。

The change is confined to that context and requires no elevation. It disappears on close. In the original windowed run, nine captures over 96 seconds left the full desktop available. This checks rendering, pause and resume; native mouse input needs a separate environment. If the bounds stay normal, look at display layout and remote sessions before blaming the browser.

[GetClipCursor](https://learn.microsoft.com/windows/win32/api/winuser/nf-winuser-getclipcursor) · [GetSystemMetrics](https://learn.microsoft.com/windows/win32/api/winuser/nf-winuser-getsystemmetrics) · [Playwright init scripts](https://playwright.dev/python/docs/api/class-browsercontext#browser-context-add-init-script)
