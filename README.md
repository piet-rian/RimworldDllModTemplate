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

ビルド結果には成否と、生成された詳細ログのパスが表示されます。整形チェックで止まった場合は、コンソールの診断を確認してください。

ビルドとコピーの後、通常起動で使う Mod フォルダを指定して配布物を照合します。

```powershell
.\Test-ModDeployment.ps1 -ModDirectory 'D:\Games\RimWorld\Mods\MyMod'
```

配布元の DLL・XML を SHA-256 で照合し、配置先に欠落、内容の不一致、配布元にない旧 DLL・XML があればエラーになります。古いファイルを残さないよう、再配置時は上記の手順でフォルダを入れ替えてください。

## NOTICE

<!-- 本テンプレートおよび本テンプレートから作成されたModで共通(この記載は派生先で消す) -->

本Modは [BSD 3-Clause “New” or “Revised” License](LICENSE) [(日本語参考訳)](https://licenses.opensource.jp/BSD-3-Clause/BSD-3-Clause.html) で提供されています。

ただし、使用している各種素材についてはライセンスが異なる場合があります。[NOTICE.md](NOTICE.md) に謝辞と共に使用している素材・ライブラリを記載してありますので、そちらから詳細を確認してください。

プルリクエストおよびイシューについては [リポジトリに対する各種貢献についての指針](https://github.com/piet-rian/.github/blob/main/CONTRIBUTING.md) を参照した上でお願いします。
