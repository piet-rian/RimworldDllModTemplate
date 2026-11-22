# RimworldDllModTemplate

RimWorld 1.7 向けの XML・C# Mod テンプレートです。.NET 10 と Harmony を使います。

## Mod の作成

1. GitHub の `Use this template` からリポジトリを作成します。
2. `About/About.xml` の Mod 名、`packageId`、作者、説明とプレビュー画像を変更します。
3. `Source` の C# 名前空間とサンプルを変更します。プロジェクトファイル名を変更する場合は `build.ps1` の参照先も更新します。DLL 名はプロジェクトファイル名から決まります。
4. XML は `1.7/Core/Defs`、`1.7/Core/Patches`、`1.7/Core/Languages` に追加します。共通の画像と音声はルートの `Textures` と `Sounds` に配置します。

## ビルドと配置

Windows に .NET 10 SDK、RimWorld 1.7、[Harmony](https://steamcommunity.com/sharedfiles/filedetails/?id=2009463077) をインストールし、PowerShell で実行します。

```powershell
.\build.ps1
```

標準の Steam 配置以外では、RimWorld 本体と Harmony Mod のルートを指定します。

```powershell
.\build.ps1 -RimWorldDir 'D:\Games\RimWorld' -HarmonyDir 'D:\Games\RimWorld\Mods\HarmonyMod'
```

DLL は `1.7/Core/Assemblies` に出力されます。ゲームの `Mods` に Mod 用フォルダを作り、`About`、`1.7`、`Sounds`、`Textures`、`LoadFolders.xml`、`LICENSE`、`NOTICE.md` をコピーします。再配置時は同じ Mod のフォルダを入れ替えます。ゲーム内で Harmony と作成した Mod を有効にすると、サンプルの Postfix が実行されたことをログで確認できます。

## ライセンス

[BSD 3-Clause](LICENSE) を適用します。派生 Mod で利用する素材やライブラリの情報は [NOTICE.md](NOTICE.md) に追記してください。
