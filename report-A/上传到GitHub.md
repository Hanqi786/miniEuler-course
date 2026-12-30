# 推送到小组 GitHub

本地目录 `D:\OSpro\miniEuler-course` 已有 `main` 和课程原版标签 `baseline-03`。如从交付的 Git bundle 恢复，可运行 `git clone miniEuler-course.bundle miniEuler-course`。

在浏览器访问 [GitHub 新建仓库](https://github.com/new)，所有者选 `Hanqi786`，仓库名填 `miniEuler-course`，可见性选 Private。保持空仓库，README、许可证和 gitignore 已由本地仓库提供。

在 PowerShell 进入本地仓库后执行：

```powershell
git remote add origin https://github.com/Hanqi786/miniEuler-course.git
git push -u origin main
git push origin baseline-03
```

确认 GitHub 上能看到 `main`、`baseline-03` 和 `交接说明.md` 后，再通过仓库设置邀请队友。队友克隆后可直接从 `main` 创建自己的实验分支。
