#!/bin/sh
# Sudoku for jailbroken Kindle - KUAL launcher.
#   auto     full-screen WAF app when /usr/bin/mesquite exists, otherwise the Kindle browser
#   waf      register the app with appmgrd (appreg.db) and start it through mesquite
#   browser  serve the game on 127.0.0.1 (busybox httpd) and open it in the Kindle browser
#   stop     stop the local server and remove the app registration
# Everything it does is logged to extensions/sudoku/sudoku.log

EXT=/mnt/us/extensions/sudoku
APP="$EXT/app"
ID=com.kual.sudoku
PORT=8384
DB=/var/local/appreg.db
LOG="$EXT/sudoku.log"

log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG" 2>/dev/null; }
say() { log "$*"; eips 1 1 "Sudoku: $*                    " >/dev/null 2>&1; }

start_waf() {
	[ -x /usr/bin/mesquite ] || { log "no /usr/bin/mesquite"; return 1; }
	command -v sqlite3 >/dev/null 2>&1 || { log "no sqlite3"; return 1; }
	sqlite3 "$DB" <<SQL >> "$LOG" 2>&1 || { log "appreg.db registration failed"; return 1; }
INSERT OR IGNORE INTO interfaces(interface) VALUES('application');
INSERT OR IGNORE INTO handlerIds(handlerId) VALUES('$ID');
INSERT OR REPLACE INTO properties(handlerId,name,value) VALUES('$ID','lipcId','$ID');
INSERT OR REPLACE INTO properties(handlerId,name,value) VALUES('$ID','command','/usr/bin/mesquite -l $ID -c file://$APP/');
INSERT OR REPLACE INTO properties(handlerId,name,value) VALUES('$ID','supportedOrientation','U');
SQL
	log "start app://$ID"
	lipc-set-prop com.lab126.appmgrd start "app://$ID" >> "$LOG" 2>&1
}

httpd_cmd() {
	if command -v httpd >/dev/null 2>&1; then echo httpd; return 0; fi
	for bb in busybox /mnt/us/extensions/sudoku/bin/busybox /mnt/us/koreader/busybox /mnt/us/libkh/bin/busybox; do
		if "$bb" httpd --help 2>&1 | grep -qi usage; then echo "$bb httpd"; return 0; fi
	done
	return 1
}

start_browser() {
	URL="file://$APP/index.html"
	if H=$(httpd_cmd); then
		[ -f "$EXT/httpd.pid" ] && kill "$(cat "$EXT/httpd.pid")" 2>/dev/null
		$H -f -p 127.0.0.1:$PORT -h "$APP" >> "$LOG" 2>&1 &
		echo $! > "$EXT/httpd.pid"
		sleep 1
		URL="http://127.0.0.1:$PORT/index.html"
	else
		log "no httpd applet found, trying file:// (blocked by some firmwares)"
	fi
	log "open browser $URL"
	lipc-set-prop com.lab126.appmgrd start "app://com.lab126.browser?url=$URL" >> "$LOG" 2>&1
}

stop_all() {
	[ -f "$EXT/httpd.pid" ] && kill "$(cat "$EXT/httpd.pid")" 2>/dev/null
	rm -f "$EXT/httpd.pid"
	lipc-set-prop com.lab126.appmgrd stop "app://$ID" >/dev/null 2>&1
	if command -v sqlite3 >/dev/null 2>&1; then
		sqlite3 "$DB" "DELETE FROM properties WHERE handlerId='$ID'; DELETE FROM handlerIds WHERE handlerId='$ID';" >> "$LOG" 2>&1
	fi
	say "stopped"
}

log "---- $1"
case "$1" in
	waf)     start_waf || say "app mode not available on this firmware" ;;
	browser) start_browser || say "could not open the browser" ;;
	stop)    stop_all ;;
	*)       start_waf || start_browser || say "could not start, see sudoku.log" ;;
esac
exit 0
