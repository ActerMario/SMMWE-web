/// @description Ventana de "Términos" propia del servidor online (dentro del juego, no una página aparte)
es = (global.idioma == 0)
// Ventana: 300 x 184 centrada en la vista
ww = 300
wh = 184
scroll = 0
scroll_max = 0
superficie = -1
cierre_hover = false
arrastrando = false
titulo = es ? "Términos de uso" : "Terms of use"
if (es)
    texto = "Estos términos se aplican a la versión web de SMM:WE y a su servidor online (cuentas y Niveles Mundiales).\n\n"
        + "1. Qué es\nUn proyecto de fans, gratuito y sin ánimo de lucro, basado en el código abierto de OpenWE. No está relacionado con Nintendo ni con los autores oficiales de SMM:WE.\n\n"
        + "2. Tu cuenta\nEres responsable de tu usuario y de tu contraseña. No compartas tu cuenta ni uses la de otra persona. La contraseña se guarda cifrada; nadie puede leerla.\n\n"
        + "3. Tus niveles\nAl publicar un nivel confirmas que lo has hecho tú y nos das permiso para mostrarlo y que otros jugadores lo jueguen. Puedes borrarlo cuando quieras.\n\n"
        + "4. No está permitido\nInsultos, discriminación o contenido sexual; spam; suplantar a otros; niveles que abusan de fallos del juego para romperlo; récords trucados.\n\n"
        + "5. Moderación\nLos niveles y cuentas que no cumplan estas normas pueden borrarse, sobre todo tras recibir reportes. Usa los reportes con cabeza: abusar de ellos también se sanciona.\n\n"
        + "6. Datos\nSolo guardamos tu usuario, tu contraseña cifrada, tus niveles y sus estadísticas (jugadas y votos). No vendemos ni compartimos datos. Si quieres borrar tu cuenta, pídelo por las redes del proyecto.\n\n"
        + "7. Sin garantías\nEl servicio puede fallar, cambiar o cerrar en cualquier momento. Guarda copia de tus niveles con el botón Exportar del Guardabot.\n\n"
        + "8. Cambios\nEstos términos pueden actualizarse. Si sigues usando el servicio, aceptas la versión nueva."
else
    texto = "These terms apply to the web version of SMM:WE and its online server (accounts and Course World).\n\n"
        + "1. What this is\nA free, non-profit fan project based on the open source OpenWE code. It is not affiliated with Nintendo or with the official SMM:WE authors.\n\n"
        + "2. Your account\nYou are responsible for your username and password. Do not share your account or use another person's. Passwords are stored hashed; nobody can read them.\n\n"
        + "3. Your levels\nBy uploading a level you confirm you made it and allow us to show it and let other players play it. You can delete it whenever you want.\n\n"
        + "4. Not allowed\nInsults, discrimination or sexual content; spam; impersonating others; levels that abuse glitches to break the game; hacked records.\n\n"
        + "5. Moderation\nLevels and accounts that break these rules may be removed, especially after reports. Report responsibly: abusing reports is also punished.\n\n"
        + "6. Data\nWe only store your username, your hashed password, your levels and their stats (plays and votes). We do not sell or share data. To delete your account, ask through the project's social networks.\n\n"
        + "7. No warranty\nThe service may fail, change or shut down at any time. Keep a copy of your levels with the Guardabot Export button.\n\n"
        + "8. Changes\nThese terms may be updated. If you keep using the service, you accept the new version."
