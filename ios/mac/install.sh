#!/bin/bash
# Ставит YAiPlay Radio на подключённый iPhone или iPad. Нужны: Xcode, вход в него с Apple ID (бесплатно) и кабель.
main() {
set -uo pipefail
link=${YAI_ZIP:-https://raw.githubusercontent.com/eai-apps/YAiPlay-Radio/ios-mac/YAi-Radio.zip}
home="$HOME/YAi-Radio" id=com.yaiplay.radio.test
stop() { echo; echo "✋ $1"; exit 1; }
echo "1 из 5. Проверяю Xcode"
app=$(ls -d /Applications/Xcode*.app 2>/dev/null | tail -1)
[ -n "$app" ] || stop "Xcode не найден. Открой App Store, найди Xcode и нажми «Загрузить»."
export DEVELOPER_DIR="$app/Contents/Developer"
xcodebuild -version 2>&1 | head -1
xcodebuild -checkFirstLaunchStatus 2>/dev/null || stop "Открой программу Xcode один раз, согласись с условиями, отметь iOS и дождись загрузки. Потом повтори команду."
echo "2 из 5. Ищу Apple ID в Xcode"
team=${YAI_TEAM:-$(defaults export com.apple.dt.Xcode - 2>/dev/null | python3 -c "
import plistlib,sys
found=[]
def walk(v):
    if isinstance(v,dict):
        if isinstance(v.get('teamID'),str): found.append((not v.get('isFreeProvisioningTeam',False),v['teamID']))
        v=list(v.values())
    if isinstance(v,list):
        for x in v: walk(x)
walk(plistlib.loads(sys.stdin.buffer.read()))
print(sorted(found)[0][1] if found else '')" 2>/dev/null)}
[ -n "$team" ] || team=$(security find-certificate -c "Apple Development" -p 2>/dev/null | openssl x509 -noout -subject 2>/dev/null | sed -nE 's/.*OU ?= ?([A-Z0-9]{10}).*/\1/p')
[ -n "$team" ] || stop "Не нашёл команду разработчика. Открой Xcode → меню Xcode вверху → Settings → Apple Accounts → нажми на свой аккаунт и дождись строки с твоим именем (Personal Team). Потом повтори команду."
echo "3 из 5. Скачиваю приложение"
rm -rf "$home/new" && mkdir -p "$home/new"
curl -fL --progress-bar -o "$home/app.zip" "$link" || stop "Не скачалось. Проверь интернет и повтори команду."
ditto -x -k "$home/app.zip" "$home/new" || stop "Файл скачался не целиком. Повтори команду."
echo "4 из 5. Ищу iPhone или iPad"
xcrun devicectl list devices --json-output "$home/devices.json" > /dev/null 2>&1
list=$(python3 - "$home/devices.json" <<'P'
import json,sys
for d in json.load(open(sys.argv[1]))['result']['devices']:
    h,c,p=d.get('hardwareProperties',{}),d.get('connectionProperties',{}),d.get('deviceProperties',{})
    if h.get('platform')=='iOS' and h.get('reality','physical')=='physical' and c.get('pairingState')=='paired' and c.get('tunnelState')!='unavailable':
        print(h['udid'],p.get('developerModeStatus','?'),p.get('name','iPhone').replace(' ','_'),sep='\t')
P
)
[ -n "$list" ] || stop "Не вижу iPhone. Подключи его кабелем, разблокируй и нажми на нём «Доверять». Потом повтори команду."
echo "$list" | cut -f3 | tr '_' ' '
echo "5 из 5. Собираю и ставлю, первый раз несколько минут. Если Mac спросит пароль от «Связки ключей», введи пароль от Mac и нажми «Разрешать всегда»"
bad=0
build() { xcodebuild -project "$home/new/YAiPlay Radio/YAiPlayRadio.xcodeproj" -scheme YAiPlayRadio -configuration Release -destination "id=$1" -derivedDataPath "$home/build" -allowProvisioningUpdates -allowProvisioningDeviceRegistration DEVELOPMENT_TEAM="$team" "${@:2}" build < /dev/null; }
while IFS=$'\t' read -r udid mode name; do
  [ "$mode" = disabled ] && { echo "✋ $name: включи на нём Настройки → Конфиденциальность и безопасность → Режим разработчика. Потом повтори команду."; bad=1; continue; }
  # сначала с общей группой приложения и виджета; бесплатному Apple ID её из Терминала часто не дают — тогда ставим без неё
  nogroup=0
  build "$udid" > "$home/log.txt" 2>&1
  code=$?
  if [ $code -ne 0 ] && grep -q "application-groups" "$home/log.txt"; then
    echo "   Apple не дал общую память для виджета. Собираю ещё раз без неё, это несколько минут."
    nogroup=1
    build "$udid" CODE_SIGN_ENTITLEMENTS= > "$home/log.txt" 2>&1
    code=$?
  fi
  if [ $code -eq 0 ] && xcrun devicectl device install app --device "$udid" "$home/build/Build/Products/Release-iphoneos/YAiPlayRadio.app" < /dev/null >> "$home/log.txt" 2>&1; then
    echo "✅ $name: установлено"
    [ $nogroup = 1 ] && echo "   Виджет на этой бесплатной установке не показывает название станции. Само приложение работает полностью."
    xcrun devicectl device process launch --device "$udid" $id < /dev/null >> "$home/log.txt" 2>&1 || echo "   Не открывается? На нём: Настройки → Основные → VPN и управление устройством → твой Apple ID → Доверять."
  else
    bad=1; echo "❌ $name: не получилось. Последнее из журнала:"; grep -E "error:|Error|ERROR" "$home/log.txt" | sort -u | tail -8
  fi
done <<< "$list"
echo "Бесплатная подпись живёт 7 дней. Потом повтори эту же команду."
exit $bad
}
main "$@"
