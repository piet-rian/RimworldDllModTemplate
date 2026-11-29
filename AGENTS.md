# C# の診断

リポジトリルートで、`--include` に変更した C# ファイルのパスを指定して診断します。

```powershell
dotnet format style Source/RimworldDllModTemplate.csproj --include Source/TemplateMod.cs --severity info --verify-no-changes
```

自動修正できる場合は、`--verify-no-changes` を外し、`--diagnostics` に修正対象の診断 ID を指定します。修正後は差分を確認し、診断と `./build.ps1` を実行します。IDE0130 の修正で名前空間を変更した場合は、XML Def に旧名前空間を含む型名参照があれば更新します。
