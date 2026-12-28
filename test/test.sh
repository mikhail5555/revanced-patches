#!/usr/bin/env bash
# Patches the original apps, converts Marktplaats to Java and runs the tests on that.
# Usage: test/test.sh Marktplaats.apk [Pepper.apk]
set -euo pipefail
APK=$(readlink -f "$1"); PEPPER=${2:+$(readlink -f "$2")}; cd "$(dirname "$0")/.."
: "${MORPHE:?}" "${APKTOOL:?path to apktool.jar}" "${DEX2JAR:?path to the dex-tools folder}"
W=$PWD/build/test; rm -rf "$W"; mkdir -p "$W"/{tools,android,cases}; T=$PWD/test

java -Xmx4g -jar "$MORPHE" patch -p "build/patches-$(cat VERSION).mpp" -o "$W/patched.apk" "$APK" | grep -E 'Applied|Saved|ERROR'
java -Xmx4g -jar "$APKTOOL" d -r -f -o "$W/app" "$W/patched.apk" > "$W/apktool.log" 2>&1
python3 "$T/tools/ctor.py" "$W/app"
{ grep -rlE 'invoke-(polymorphic|custom)' "$W"/app/smali* || true; } | xargs -r rm
# Spread the classes over more files, the repaired constructors make some of them too big.
python3 - "$W/app" <<'P'
import os,sys,shutil
r=sys.argv[1]; dirs=sorted(d for d in os.listdir(r) if d.startswith('smali')); n=len(dirs)+1
for d in dirs:
    fs=sorted(os.path.join(b,f) for b,_,x in os.walk(f'{r}/{d}') for f in x)
    if len(fs)<4000: continue
    t=f'{r}/smali_classes{n}'; n+=1
    for p in fs[len(fs)//2:]:
        q=os.path.join(t,os.path.relpath(p,f'{r}/{d}')); os.makedirs(os.path.dirname(q),exist_ok=True); shutil.move(p,q)
P
java -Xmx4g -jar "$APKTOOL" b -o "$W/app.apk" "$W/app" >> "$W/apktool.log" 2>&1
java -Xmx4g -cp "$DEX2JAR/lib/*" com.googlecode.dex2jar.tools.Dex2jarCmd -f -n -o "$W/raw.jar" "$W/app.apk" > "$W/dex2jar.log" 2>&1
javac -nowarn -cp "$DEX2JAR/lib/*" -d "$W/tools" "$T"/tools/*.java
java -Xmx4g -cp "$W/tools:$DEX2JAR/lib/*" Itf "$W/raw.jar" "$W/app.jar"
java -Xmx4g -cp "$W/tools:$DEX2JAR/lib/*" StubGen "$W/app.jar" "$W/android.jar"
javac -nowarn -XDignore.symbol.file -cp "$W/app.jar:$W/android.jar" -d "$W/android" $(find "$T/android" -name '*.java')
CP="$W/android:$W/app.jar:$W/android.jar"
javac -nowarn -XDignore.symbol.file -cp "$CP" -d "$W/cases" "$T"/cases/*.java

run() { timeout 200 java -XX:+UnlockDiagnosticVMOptions -XX:-BytecodeVerificationRemote -XX:-BytecodeVerificationLocal -cp "$W/cases:$CP" "$@" | grep -v 'KoinApplication'; }
FAILED=0
echo "== Search"; run SearchTest | tee "$W/search.log"; grep -q ' 0 failed' "$W/search.log" || FAILED=1
echo "== Notifications"; run NotificationTest || FAILED=1
echo "== Maps, no MicroG-RE"; run MapsTest com.google.android.gms none || FAILED=1
if [ -n "${MICROG_APK:-}" ]; then
  for dex in $(unzip -Z1 "$MICROG_APK" | grep -E '^classes[0-9]*\.dex$'); do
    unzip -p "$MICROG_APK" "$dex" > "$W/microg.dex"
    if grep -aq 'Lcom/google/android/gms/maps/internal/CreatorImpl;' "$W/microg.dex"; then
      java -Xmx4g -cp "$DEX2JAR/lib/*" com.googlecode.dex2jar.tools.Dex2jarCmd -f -n -o "$W/microg.jar" "$W/microg.dex" > /dev/null 2>&1; break
    fi
  done
  echo "== Maps, MicroG-RE 8"; run MapsTest app.morphe.android.gms app.morphe.android.gms "$W/microg.jar" || FAILED=1
fi
if [ -n "$PEPPER" ]; then
  echo "== Pepper"
  java -Xmx4g -jar "$MORPHE" patch -p "build/patches-$(cat VERSION).mpp" -o "$W/pepper.apk" "$PEPPER" > "$W/pepper.log" 2>&1 || true
  if grep -q 'Applied: Disable update prompt' "$W/pepper.log" && [ -f "$W/pepper.apk" ]; then echo "  pass  applied"; else echo "  FAIL  see $W/pepper.log"; FAILED=1; fi
fi
exit $FAILED
