git status # 查看当前状态,查看哪些文件被修改了
git add .  # 添加所有文件到暂存区
git commit -m "xxx" # 冒号内填写提交信息
git log --oneline # 查看提交记录
git push origin master # 推送到远程仓库
git pull origin master  拉取远程仓库

> **git remote add origin https://github.com/xxx/xxx.git**
#添加远程仓库
#origin是远程仓库的名字，可以自己起。

> **git remote -v**
#显示远程仓库
#fetch: 获取远程仓库的更新
#push: 推送远程仓库的更新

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
#存档记录

> **git log --oneline**
a2a2f18 (HEAD -> main) add readme/git_actiom.md
8efe288 (origin/main) init project
>git show a2a2f18 查看提交信息

> **git push origin main**
#推送到远程仓库
#第一次用会把本地 main 分支和远程 origin/main 关联起来。
#以后用git push，会自动关联。
#main 是本地分支，origin/main 是远程分支。

> **git pull origin main**
#拉取远程仓库

> **git fetch origin**
#orrigin 是远程仓库的名字。
#拉取远程仓库，但不合并到本地分支。

> **git merge origin/main**
#合并远程仓库的更新到本地分支。

::: tip
常用命令
git init：把一个普通文件夹变成 Git 仓库
git clone 仓库地址：把远程仓库复制到本地
git status：查看当前状态，这是最常用的检查命令
git add 文件名 或 git add .：把改动加入暂存区
git commit -m "说明"：把暂存区内容提交到本地仓库
git log --oneline：看提交历史
git diff：看还没暂存的改动
git diff --staged：看已经暂存但还没提交的改动
分支相关

git branch：查看本地分支
git switch 分支名：切换分支
git switch -c 新分支名：创建并切换到新分支
git merge 分支名：把某个分支合并进当前分支
远程协作

git remote -v：查看远程仓库地址
git fetch：拉取远程最新信息，但不合并
git pull：拉取并合并
git push：把本地提交推到远程
git push -u origin main：第一次推送并建立关联
偶尔很有用

git stash：临时把当前改动收起来
git stash pop：把刚才收起来的改动恢复出来
git restore 文件名：撤销工作区里某个文件的修改
git rm 文件名：删除文件并纳入 Git 管理
:::