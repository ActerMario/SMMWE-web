B="/d/Neizan/SMM_WE 3.5.1 Portable"
cd "$B/SMM-WE-OpenWE"; MSYS_NO_PATHCONV=1 robocopy . D:/Temp/smmwe-src /MIR /MT:16 /XD .git build node_modules .wrangler /NFL /NDL /NJH /NJS /NP >/dev/null
cd "$B/SMM-WE-HD"; MSYS_NO_PATHCONV=1 robocopy . D:/Temp/smmwe-src-hd /MIR /MT:16 /XD .git build node_modules .wrangler "D:\Neizan\SMM_WE 3.5.1 Portable\SMM-WE-HD\tools\hd" /XF .git /NFL /NDL /NJH /NJS /NP >/dev/null
cd /d/Temp/smmwe-src; SMMWE_OUT=D:/Temp/smmwe-out2 IGOR_EXTRA="--debug --dbgp=6509" bash tools/build.sh > D:/Temp/smmwe-build/out.txt 2>&1
echo "3.0.0:"; grep -i "error :\|IndexOutOf" D:/Temp/smmwe-build/build.log | head -3; grep -a vista D:/Temp/smmwe-build/out.txt; grep -c snw_spr_NSMBU_spikeblock D:/Temp/smmwe-out2/html5game/SMM_WE.js; node --check D:/Temp/smmwe-out2/html5game/SMM_WE.js && cp -r D:/Temp/smmwe-out2/. D:/Temp/smmwe-out/ && echo 300_lista
cd /d/Temp/smmwe-src-hd; SMMWE_BUILD_TMP=D:/Temp/smmwe-build-hd SMMWE_OUT=D:/Temp/smmwe-out-hd IGOR_EXTRA="--debug --dbgp=6509" bash tools/build.sh > D:/Temp/smmwe-build-hd/out.txt 2>&1
echo "HD:"; grep -i "error :\|IndexOutOf" D:/Temp/smmwe-build-hd/build.log | head -3; grep -a vista D:/Temp/smmwe-build-hd/out.txt
bash D:/Temp/hd/solo.sh
