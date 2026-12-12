# AquosControlRest

AquosをコントロールするHTTP API

# 準備

## 必要なパッケージのインストール
### コマンド例
```shell
sudo apt install zlib1g-dev libjpeg-dev libjpeg-dev python3-dev
``` 

## node.jsのインストール
1. ~/home/.local/ を作成し移動
2. https://nodejs.org/ja/download から適切なビルド済みバイナリをDLし展開
3. ~/home/.local/bin/にnodeなどのシンボリックリンクを作成
4. ~/home/.local/bin/にPATHを通す

### コマンド例
```shell
cd
mkdir .local
cd .local
wget https://nodejs.org/dist/v22.19.0/node-v22.19.0-linux-x64.tar.xz  # 環境に合ったビルドを選ぶ
tar Jxf node-v22.19.0-linux-x64.tar.xz
mkdir bin
cd bin
ln -s ../node-v22.19.0-linux-x64/bin/node ./
ln -s ../node-v22.19.0-linux-x64/bin/npm ./
ln -s ../node-v22.19.0-linux-x64/bin/npx ./
ln -s ../node-v22.19.0-linux-x64/bin/corepack ./
vi ~/.bashrc
# 下記を追記
export PATH="$HOME/.local/bin:$PATH"
```

## npm install
1. AquosControlRestのディレクトリでnpm installを実行

### コマンド例
```shell
cd AquosControlRest
npm install
```

## サービス設定
etc/ のユニットはテンプレートで、ユーザー名やパスはインストール時に置換されます。
SSHポートフォワードの接続先は /etc/aquos-ssh-forward.env で指定します
（etc/aquos-ssh-forward.env_sample を参照。リポジトリには含めません）。

### コマンド例
```shell
cd AquosControlRest
./etc/install.sh
sudo vi /etc/aquos-ssh-forward.env   # 接続先を設定
sudo systemctl start aquos_control_rest.service aquos-ssh-forward.service
```

## 設定
環境変数で上書きできます（未指定時は既定値）。

| 変数 | 既定値 | 用途 |
| --- | --- | --- |
| AQUOS_IP | 192.168.1.32 | テレビのIPアドレス |
| AQUOS_PORT | 10002 | テレビの制御ポート |
| REMO_IP | 192.168.1.200 | Nature RemoのIPアドレス |
| AQUOS_TIMEOUT_MS | 5000 | テレビ応答のタイムアウト |
| PORT | 3000 | HTTP APIの待受ポート |
| API_TOKEN | （未設定） | 設定すると `Authorization: Bearer <token>` ヘッダーが必須になる |

## PS4操作について
/ps4 エンドポイントは ps4-waker コマンドが必要です（別途インストールしてください）。

## 認証
外部（IFTTTなど）から呼ぶ場合は、必ずAPI_TOKENを設定してください。
トークンはリポジトリに含めず、/etc/aquos-control-rest.env に書きます
（etc/aquos-control-rest.env_sample を参照）。

```shell
openssl rand -hex 32   # トークンを生成
sudo vi /etc/aquos-control-rest.env   # API_TOKEN=<生成した値>
sudo systemctl restart aquos_control_rest.service
```

呼び出し側はヘッダー `Authorization: Bearer <token>` を付けます。
IFTTTのWebhooksアクションでは Additional Headers 欄に書けます。
リバースプロキシ経由で公開する場合のnginx設定例は
etc/nginx-smarthome.conf.example を参照してください。
