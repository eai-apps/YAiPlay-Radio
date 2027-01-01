#!/bin/bash
# Проходит по приложению на симуляторе: запуск с кодом для страницы → пауза → снимок. Результаты кода — в native.log.
# simulator.sh <имя симулятора> <папка снимков> <путь к .app>
NAME="$1"; KIND="$2"; DIR="shots/$2"; APP="$3"; ID=com.yaiplay.radio; BAD=0
mkdir -p "$DIR"
SIM=$(xcrun simctl list devices available | grep "$NAME" | tail -1 | grep -oE "[0-9A-F-]{36}")
echo "== $NAME $SIM"
xcrun simctl boot "$SIM"; xcrun simctl bootstatus "$SIM" -b > /dev/null
xcrun simctl spawn "$SIM" defaults write -g AppleLanguages -array ru
xcrun simctl status_bar "$SIM" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcrun simctl install "$SIM" "$APP" || exit 1
xcrun simctl spawn "$SIM" log stream --style compact --predicate 'eventMessage CONTAINS "[YAi]"' >> "$DIR/native.log" 2>/dev/null &
LOG=$!

# Помощники на странице: нажать видимую кнопку с текстом, подождать, проверить слова
read -r -d '' LIB <<'JS'
const wait=(ms)=>new Promise(r=>setTimeout(r,ms));
const vis=(e)=>{const b=e.getBoundingClientRect();return b.width>0&&b.height>0&&getComputedStyle(e).visibility!=='hidden'};
const find=(t)=>[...document.querySelectorAll('button,a')].filter(vis).find(e=>(e.innerText+' '+(e.getAttribute('aria-label')||'')+' '+(e.title||'')).toLowerCase().includes(t.toLowerCase()));
const tap=async(t,ms=8000)=>{for(let k=0;k<ms/250;k++){const e=find(t);if(e){e.click();await wait(700);return}await wait(250)}throw new Error('нет кнопки: '+t)};
const pad=innerWidth>=768;
const go=async(a,b)=>{if(pad)return tap(b);await tap('Ещё');const l=[...document.querySelectorAll('button')].filter(vis).filter(e=>e.innerText.trim()===a).pop();if(!l)throw new Error('нет раздела: '+a);l.click();await wait(700)};
const text=()=>document.body.innerText;
const words=()=>{const m=text().match(/(?<![\p{L}\p{N}])(PRO|VIP|PREMIUM|APK|Android|купить|платн\p{L}*|подписк\p{L}*|админ\p{L}*)(?![\p{L}\p{N}])/giu);return m?'СЛОВА: '+m.join(', '):'слова чисто'};
JS

# Снимок экрана плеера иногда зависает и подвешивает всю машину — не дольше 90 секунд
shot() { perl -e 'alarm 90; exec @ARGV' xcrun simctl io "$SIM" screenshot "$DIR/$1.png" > /dev/null 2>&1 || echo "снимок $1 не получился"; }

screen() { # имя, код, секунд до снимка, [аргументы]
  local name="$1" js="$2" sec="$3"; shift 3
  # audio — только звук, без снимков: они подвешивают машину, и журнал теряет строки
  [ "$KIND" = audio ] && { case "$name" in 11-first|12-player) ;; *) return ;; esac; }
  echo "[YAi] ---- $name" >> "$DIR/native.log"
  xcrun simctl terminate "$SIM" $ID 2>/dev/null
  xcrun simctl launch "$SIM" $ID -YAiJS "$LIB $js" "$@" > /dev/null || BAD=1
  sleep "$sec"
  [ -n "$NOSHOT" ] || shot "$name"
}

# Графика симулятора на GitHub очень медленная: обычно короткий проход, все экраны — с YAI_FULL=1
full() { [ -n "$YAI_FULL" ] && screen "$@"; }

screen 01-main "return words()+' | ширина '+innerWidth+'×'+innerHeight+' | станций на экране: '+document.querySelectorAll('img').length" 16
full 02-more "await tap('Ещё'); return words()" 14
full 03-genres "await tap('Жанры'); return words()" 16
full 04-globe "await go('Глобус','Глобус радио'); return words()" 24
full 05-moods "await go('Настроение','Настроение'); return words()" 16
full 06-webcams "await go('Веб-камеры','Веб-камеры'); return words()" 20
screen 07-themes "await go('Оформление','Оформление'); return words()" 14
full 08-info "await go('О проекте','Информация'); return words()" 14
full 09-artists "await tap(pad?'Группы':'Артисты'); return words()" 18
full 10-sync "if(pad)await tap('Профиль');else{await tap('Ещё');await tap('Вход и синхронизация')} return words()" 15
full 11-privacy "location.href='./privacy.html'; return 1" 14

# Тестовая станция: играет, название песни приходит, звук идёт в фоне
ST=$(python3 -c "
import base64,json
s=json.dumps(['test-live-0001','YAi Test FM','http://127.0.0.1:8765/live.mp3','','Test'],separators=(',',':'))
print('yaiplayradio://open?h=%23st%3D'+base64.urlsafe_b64encode(s.encode()).decode().rstrip('='))")
PLAY="for(let k=0;k<60&&!text().includes('YAi Test FM');k++)await wait(250); await tap('Слушать'); for(let k=0;k<40&&!text().includes('Проверка');k++)await wait(250); const ok=text().includes('Проверка')?'песня видна':'ПЕСНИ НЕТ';"
# Первое подключение в только что созданном симуляторе бывает дольше 9 секунд — разогрев, результат не считаем
NOSHOT=1 screen 11-first "$PLAY return 'разогрев: '+(ok[0]==='п')" 24 -YAiOpen "$ST"
# Настоящая станция из каталога
screen 17-real "await tap('Слушать'); await wait(9000); return text().slice(0,300)" 24
[ "$KIND" != ipad ] && NOSHOT=1 # на iPhone здесь важен звук, а не снимок
screen 12-player "$PLAY await wait(1500); return ok+' | '+words()" 24 -YAiOpen "$ST"
# Машина GitHub иногда отвечает дольше 9 секунд, и страница сдаётся — для проверки звука запускаем ещё раз
if [ "$KIND" = audio ]; then
  for k in 1 2 3; do
    tail -4 "$DIR/native.log" | grep -q "playing=1" && break
    echo "повторный запуск $k"; sleep 20
    screen 12-player "$PLAY await wait(1500); return 'повтор: '+(ok[0]==='п')+' | '+words()" 24 -YAiOpen "$ST"
  done
fi
full 13-equalizer "$PLAY await tap('Эквалайзер'); await tap('Мощный бас'); await wait(1500); return ok" 26 -YAiOpen "$ST"
full 14-alarm "$PLAY await tap('Будильник'); return ok" 24 -YAiOpen "$ST"
xcrun simctl launch "$SIM" com.apple.Preferences > /dev/null; sleep 12 # приложение в фоне
[ "$KIND" = audio ] || shot 15-background
xcrun simctl launch "$SIM" $ID > /dev/null; sleep 4
[ -n "$NOSHOT" ] || shot 16-back

if [ "$KIND" = audio ]; then
# Обрыв связи: станция пропала и вернулась — приложение должно заиграть снова само
drop() { # имя, секунд без станции
  echo "[YAi] ---- $1" >> "$DIR/native.log"
  pkill -f ios/tests/server.py; sleep "$2"
  nohup python3 ios/tests/server.py >> /tmp/server.log 2>&1 &
  for k in $(seq 60); do nc -z 127.0.0.1 8765 && break; sleep 1; done; echo "[YAi] станция вернулась" >> "$DIR/native.log"
  sleep 40
  echo "[YAi] ---- end $1" >> "$DIR/native.log"
}
drop 18-screen 30   # на экране, дольше 12-секундного таймера страницы
xcrun simctl launch "$SIM" com.apple.Preferences > /dev/null; sleep 15
drop 19-background 30
drop 20-tunnel 120
fi

kill $LOG
cp "$DIR/native.log" /tmp/n.log
grep -vE "^Filtering|^Timestamp" /tmp/n.log | sed -E 's/^[0-9-]+ //' | tail -200
xcrun simctl shutdown "$SIM"

grep -q "js FAIL\|СЛОВА:" /tmp/n.log && BAD=1
[ "$KIND" != audio ] && grep -q "ПЕСНИ НЕТ" /tmp/n.log && BAD=1
grep -q "playing via engine" /tmp/n.log || { echo "Плеер не заиграл"; BAD=1; }
grep -q "playing=1 state=2" /tmp/n.log || { echo "В фоне звук не идёт"; BAD=1; }
for d in 18-screen 19-background 20-tunnel; do
  [ "$KIND" = audio ] || break
  sed -n "/---- $d/,/---- end $d/p" /tmp/n.log | sed -n '/станция вернулась/,$p' | grep -q "playing via engine" || { echo "После обрыва не заиграл: $d"; BAD=1; }
done
exit $BAD
