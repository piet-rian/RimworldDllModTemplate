# RimworldDllModTemplate

RimWorld 1.7 向けの XML・C# Mod テンプレートです。.NET 10 と Harmony を使います。

## Mod の作成

1. GitHub の `Use this template` からリポジトリを作成します。
2. `About/About.xml` の Mod 名、`packageId`、作者、説明とプレビュー画像を変更します。
3. `Source` の C# 名前空間とサンプルを変更します。プロジェクトファイル名を変更する場合は `build.ps1` の参照先も更新します。DLL 名はプロジェクトファイル名から決まります。
4. XML は `1.7/Core/Defs`、`1.7/Core/Patches`、`1.7/Core/Languages` に追加します。共通の画像と音声はルートの `Textures` と `Sounds` に配置します。

## ビルドと配置

WSL/Linux に .NET 10 SDK をインストールしてください。RimWorld 1.7 と [Harmony](https://steamcommunity.com/sharedfiles/filedetails/?id=2009463077) は Windows Steam にインストールし、WSL から `/mnt/c/...` のように参照できる状態にします。既定値は標準 Steam 配置です。

```bash
./build-and-deploy.sh
```

スクリプトは整形チェック、Release ビルド、Windows 側の `RimWorld/Mods/RimworldDllModTemplate` への同期、配置検証を順に実行します。RimWorld 本体・Harmony・配置先は環境変数または引数で変更できます。

```bash
RIMWORLD_DIR='/mnt/d/SteamLibrary/steamapps/common/RimWorld' \
HARMONY_DIR='/mnt/d/SteamLibrary/steamapps/workshop/content/294100/2009463077' \
MOD_DIR='/mnt/d/SteamLibrary/steamapps/common/RimWorld/Mods/MyMod' ./build-and-deploy.sh

./build-and-deploy.sh --rimworld-dir '/mnt/d/SteamLibrary/steamapps/common/RimWorld' \
  --harmony-dir '/mnt/d/SteamLibrary/steamapps/workshop/content/294100/2009463077' \
  --mod-dir '/mnt/d/SteamLibrary/steamapps/common/RimWorld/Mods/MyMod'
```

DLL は `1.7/Core/Assemblies` に出力されます。配置時は `About`、`1.7`、`Sounds`、`Textures` と `LoadFolders.xml`、`LICENSE`、`NOTICE.md` を同期します。同期対象フォルダー内に配布元にないファイルがある場合は削除されます。ビルドに失敗した場合は配置しません。

配置済み Mod は個別に検証できます。

```bash
./verify-deployment.sh '/mnt/c/Program Files (x86)/Steam/steamapps/common/RimWorld/Mods/RimworldDllModTemplate'
```

配置先の DLL・XML を配布元と照合し、欠落、内容の不一致、配布元にない旧 DLL・XML を検出します。

## NOTICE

<!-- NOTECCE部は本テンプレートおよび本テンプレートから作成されたModで共通(消さない) -->

本Modは [BSD 3-Clause “New” or “Revised” License](LICENSE) [(日本語参考訳)](https://licenses.opensource.jp/BSD-3-Clause/BSD-3-Clause.html) で提供されています。

ただし、使用している各種素材についてはライセンスが異なる場合があります。[NOTICE.md](NOTICE.md) に謝辞と共に使用している素材・ライブラリを記載してありますので、そちらから詳細を確認してください。

プルリクエストおよびイシューについては [リポジトリに対する各種貢献についての指針](https://github.com/piet-rian/.github/blob/main/CONTRIBUTING.md) を参照した上でお願いします。
