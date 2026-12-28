# libcambiahd.so para la APK (la copia tools/build_android.sh)
cd "$(dirname "$0")"; B="$LOCALAPPDATA/Android/Sdk/ndk/30.0.16248370/toolchains/llvm/prebuilt/windows-x86_64/bin/clang++.exe"
for a in arm64-v8a:aarch64-linux-android armeabi-v7a:armv7a-linux-androideabi x86_64:x86_64-linux-android; do
	mkdir -p "jni/${a%%:*}"
	"$B" --target=${a##*:}24 -O2 -shared -fPIC -static-libstdc++ -fno-exceptions -fno-rtti -s -Wl,-z,max-page-size=16384 -o "jni/${a%%:*}/libcambiahd.so" cambia_hd_jni.cpp || exit 1
done; ls -la jni/*/*
