git status # 查看当前状态,查看哪些文件被修改了
git add .  # 添加所有文件到暂存区
git commit -m "xxx" # 冒号内填写提交信息
git log --oneline # 查看提交记录
git push origin master # 推送到远程仓库
git pull origin master  拉取远程仓库


> **git status**
Changes to be committed:
        new file:   app.py
#这个文件已经准备好提交了。
        modified:   app.py
#这个文件已经修改过了，但还没有保存。
#git diff # 查看修改
#git diff --cached #查看暂存区

> **git commit -m "xxx"**
#正式保存一个版本，并写一条说明

> **git log --oneline**
a2a2f18 (HEAD -> main) add readme/git_actiom.md
8efe288 (origin/main) init project
>git show a2a2f18 查看提交信息

> **git push origin main**
#推送到远程仓库
#第一次用会把本地 main 分支和远程 origin/main 关联起来。
#以后用git push，会自动关联。

