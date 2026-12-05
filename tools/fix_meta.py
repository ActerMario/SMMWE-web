# Añade a index.html las etiquetas Open Graph / Twitter para que, al compartir el enlace de la web
# (Discord, WhatsApp, Twitter...), salga una ficha con título, descripción e imagen (preview.png).
import sys, time
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
URL = 'https://actermario.github.io/SMMWE-web/'
# La imagen lleva la hora de compilación para que Discord no siga enseñando la de antes
V = str(int(time.time()))
meta = '''
        <!-- Ficha al compartir el enlace (Open Graph / Twitter) -->
        <meta name="description" content="Super Mario Maker: World Engine para navegadores con online" />
        <meta name="theme-color" content="#f9c300" />
        <meta property="og:type" content="website" />
        <meta property="og:site_name" content="SMMWE Web" />
        <meta property="og:title" content="SMMWE Web" />
        <meta property="og:description" content="Super Mario Maker: World Engine para navegadores con online" />
        <meta property="og:url" content="%s" />
        <meta property="og:image" content="%spreview.png?v=%s" />
        <meta property="og:image:width" content="1152" />
        <meta property="og:image:height" content="648" />
        <meta name="twitter:card" content="summary_large_image" />
        <meta name="twitter:title" content="SMMWE Web" />
        <meta name="twitter:description" content="Super Mario Maker: World Engine para navegadores con online" />
        <meta name="twitter:image" content="%spreview.png?v=%s" />
''' % (URL, URL, V, URL, V)
if 'og:title' in s:
    print('ficha de enlace: ya puesta')
elif '</title>' in s:
    open(p, 'w', encoding='utf-8').write(s.replace('</title>', '</title>' + meta, 1))
    print('ficha de enlace: añadida')
else:
    print('ficha de enlace: NO se encontró <title>')
    sys.exit(1)
