# 为什么正文变了，头图还是旧的？ / New text, old header image

一次更新 GitHub 个人主页时，未登录的浏览器已经能看到新正文和两张新预览，头图却还是旧照片。新图尺寸是 1800 × 580，网页实际加载的仍是 1600 × 450。几分钟后，同一个网址返回了新尺寸。期间没有再次提交，也没有重跑部署。

After a profile update, a signed-out browser showed the new text and two new previews, but the old header. The new image measured 1800 × 580; the browser still loaded 1600 × 450. A few minutes later, the same URL returned the new dimensions. No second commit or redeployment was needed.

## 先分清两个网址 / Identify the page

- `github.com/OWNER` 的个人简介来自同名仓库的 README。正文正确、图片旧，先核对图片地址。 / The profile at `github.com/OWNER` renders the matching repository’s README. When the text is current, check the image URL.
- `OWNER.github.io` 是另一个站点。用 Pages 部署的网站，先核对实际发布的提交。 / A site at `OWNER.github.io` is separate. Check which commit Pages actually published.

下面的 PowerShell 命令只读取已获授权的仓库与公开页面，不需要管理员权限，不修改仓库或系统设置，也不需要回滚。先把占位符换成自己的仓库和网址。只把公开网址交给未登录的客户端。

These PowerShell commands read a repository you have access to and its public pages. They require no administrator rights, make no repository or system changes and need no rollback. Substitute your own repository and URLs. Use only public URLs for signed-out checks.

## 个人主页：浏览器实际读到了哪张图？ / Profile: which image loaded?

在已打开的 GitHub 个人主页上，用浏览器的开发者工具选中头图对应的 `img`。在控制台分别查看 `$0.currentSrc`、`$0.naturalWidth` 和 `$0.naturalHeight`。后两项是图片自身的显示尺寸，不是网页把它缩放后的宽高。

In the browser’s developer tools, select the profile header’s `img` element. Inspect `$0.currentSrc`, `$0.naturalWidth` and `$0.naturalHeight` in the console. The latter two report the image’s intrinsic dimensions rather than its scaled layout size.

如果地址仍指向旧文件，检查 README 的路径、大小写和分支。如果同一地址先后出现了两个尺寸，说明不同时间读到了不同版本，单凭这个现象还不能定位是哪一层缓存。尺寸相同的两张图要直接比内容。需要立即切换时，用新文件名并在同一提交里更新引用。

If the URL points to an old file, check the README path, capitalization and branch. Two dimensions at the same URL show that different versions were served, but do not locate the cache. Compare the actual images if their sizes match. For an immediate change, use a new filename and update the reference in the same commit.

## Pages：哪一次发布？ / Pages: which deployment?

在要发布的本地仓库里运行。先看当前提交是否就是目标分支的最新提交，再看这个提交的运行记录。不要只看列表最上面那次成功。

Run this in the local repository. First compare your intended commit with the tip of the publishing branch. Then inspect runs for that commit, rather than the latest green row.

```powershell
$repo = 'OWNER/REPOSITORY'
$branch = 'main'
$wanted = git rev-parse HEAD
$remote = gh api "repos/$repo/commits/$branch" --jq '.sha'
$wanted
$remote
gh run list --repo $repo --commit $wanted --json name,status,conclusion,url
```

直接从分支构建的 Pages 站点还可以检查以下两项。第一行给出实际来源目录；第二行的 `commit` 应与目标提交一致，`status` 应为 `built`。若站点通过自定义 Actions 部署，请改查对应运行里的部署任务和产物来源。

For branch-built Pages, check the source directory below. In the second response, expect the intended `commit` and a `status` of `built`. With a custom Actions deployment, check the deployment job and the source of its artifact instead.

```powershell
gh api "repos/$repo/pages" --jq '{build_type,source}'
gh api "repos/$repo/pages/builds/latest" --jq '{commit,status}'
```

最后在浏览器退出登录的窗口打开目标页面，点一次刚改的功能。也可以先查静态 HTML 中只在新版出现的文字，把 `$marker` 换成自己的标记。若页面由脚本生成，在浏览器里核对渲染后的内容。

Finally, open the page signed out and try the changed control. For static HTML, you can first look for a string unique to the new page. Replace `$marker` below. For JavaScript-rendered content, inspect the rendered result in the browser.

```powershell
$page = 'https://OWNER.github.io/REPOSITORY/'
$marker = 'id="new-control"'
$html = curl.exe -q --silent --show-error --fail --max-time 30 $page
if ($LASTEXITCODE -ne 0) { throw 'Page request failed' }
($html -join "`n").Contains($marker)
```

`True` 只说明响应中有这段文字。若返回 `False`，先核对发布目录、重定向和生成后的 HTML。匿名访问返回 404，只能说明这个地址没有公开返回内容；不能据此断言仓库已删除。

`True` only confirms that the response contains the marker. For `False`, check the publishing directory, redirects and generated HTML. An anonymous 404 does not distinguish a deleted repository from a private one or a missing path.

[发布与工作流排障 / Publishing and workflow checks](github-repository-publishing.md)
