# C# の診断

作業前に `../RIMWORLD_GUIDE.md` の「C# の診断」を確認します。このプロジェクトでは、リポジトリルートで変更した C# ファイルのパスを `--include` に指定します。

```bash
dotnet format style Source/RimworldDllModTemplate.csproj --include Source/TemplateMod.cs --severity info --verify-no-changes
```

修正後は上記の診断と `./build-and-deploy.sh` を実行します。
