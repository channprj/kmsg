# kmsg版本管理

`kmsg`使用包含ISO周的版本格式(HeadVer2)。

```text
{head}.{yearweek}.{patch}
```

示例:

```text
2.2653.0
```

## 唯一来源

仓库根目录的`VERSION`是唯一版本来源，文件内容不包含开头的`v`。

构建时，SwiftPM插件会验证格式并生成`BuildVersion`。`kmsg --version`、`kmsg status`与发布产物均使用同一数值。

## 字段含义

- `head`: 不小于1。在破坏性变更或重大里程碑时手动递增，且不会降低
- `yearweek`: ISO 8601周历年份的后两位加两位周数，按`Asia/Seoul`时区在周一00:00切换
- `patch`: 当周首个版本为`0`，追加发布时依次递增

Git标签使用`v`前缀。

```text
v2.2653.0
```

## 操作规则

- 创建发布标签前更新`VERSION`
- 新一周的首次发布使用`patch=0`
- 同一周追加发布只增加`patch`
- 提升`head`不会重置`patch`，只有进入新的一周才归`0`
- 二进制报告的版本与标签不一致时，发布流程必须失败

## 提升版本

不要手工编辑`VERSION`，请使用项目提供的命令。

```bash
make release
make release-major
```

`make release`通过`sh scripts/headver2.sh bump`发布版本号；`head`保存在`.headver2`中，由`make release-major`提升。修改前可先查看下一个版本。

```bash
sh scripts/headver2.sh next
```

自动化会依次完成下一版本验证、`VERSION`与`.headver2`更新、`chore(release): v<version>`提交以及带注释的标签创建。

完整流程请参阅[英文版本管理文档](https://github.com/channprj/kmsg/blob/main/VERSIONING.md)。
