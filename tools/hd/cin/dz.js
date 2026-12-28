const z=require('zlib'),f=require('fs');for(const p of process.argv.slice(2))f.writeFileSync(p.replace('.Nin_NX_NVN.zs','.bin'),z.zstdDecompressSync(f.readFileSync(p)))
