# CONFIGURACIÓN DEL BACKEND - PASO A PASO

## 📁 PASO 1: Crear carpeta `/api` en XAMPP

1. Abre el Explorador de Archivos
2. Ve a: `C:\xampp\htdocs\`
3. Crea una carpeta llamada **`api`** (si no existe)
4. La ruta debe quedar: `C:\xampp\htdocs\api\`

---

## 📄 PASO 2: Copiar los archivos PHP

1. Desde la carpeta del proyecto Flutter, ve a: `backend/`
2. Copia estos 3 archivos:
   - `login.php`
   - `crear_ticket.php`
   - `mis_tickets.php`
3. Pégalos en: `C:\xampp\htdocs\api\`

**Resultado final:**
- `C:\xampp\htdocs\api\login.php`
- `C:\xampp\htdocs\api\crear_ticket.php`
- `C:\xampp\htdocs\api\mis_tickets.php`

---

## 🗄️ PASO 3: Crear la Base de Datos

### Opción A: Usando phpMyAdmin (MÁS FÁCIL)

1. Abre el navegador: http://localhost/phpmyadmin
2. Click en **"Nueva"** o **"New"** (arriba a la izquierda)
3. Nombre de BD: **`sistema_soporte_unificado`**
4. Click en **"Crear"**
5. Ve a la pestaña **"SQL"**
6. Copia el contenido de: `backend/crear_base_datos.sql`
7. Pega en el editor SQL y click en **"Ejecutar"**

### Opción B: Usando línea de comandos

```bash
cd C:\xampp\mysql\bin
mysql -u root -p < "C:\xampp\htdocs\App\backend\crear_base_datos.sql"
```
(Presiona Enter cuando pida contraseña, en XAMPP por defecto es vacía)

---

## ✅ PASO 4: Verificar que todo funciona

1. Abre el navegador
2. Ve a: `http://localhost/api/login.php`
3. Deberías ver un JSON con error (lo cual es correcto, porque no enviamos datos)

### Prueba real desde la terminal:

```powershell
$url = 'http://localhost/api/login.php'
$body = @{usuario = 'juan.perez'; password = 'mipassword123'} | ConvertTo-Json
Invoke-WebRequest -Uri $url -Method Post -Body $body -ContentType 'application/json' -UseBasicParsing
```

Deberías ver:
```json
{
  "success": true,
  "message": "Inicio de sesión exitoso",
  "data": {
    "token": "...",
    "usuario": {...}
  }
}
```

---

## 👤 USUARIOS DE PRUEBA

Ya están creados en la BD. Puedes usarlos:

| Usuario | Contraseña | Departamento |
|---------|-----------|--------------|
| juan.perez | mipassword123 | Administración |
| maria.garcia | segura456 | Recursos Humanos |
| carlos.lopez | contra789 | Sistemas |
| ana.martinez | pass2024 | Contabilidad |

---

## 🔧 SOLUCIÓN DE PROBLEMAS

### "No se puede conectar al API desde la app"
- ✅ Verifica que XAMPP esté corriendo (Apache y MySQL en verde)
- ✅ Verifica la URL en `lib/utils/constants.dart`
- ✅ Si usas emulador Android, cambia `localhost` por `10.0.2.2`

### "Error de BD: Unknown database 'sistema_soporte_unificado'"
- ✅ Ejecuta el script SQL nuevamente en phpMyAdmin
- ✅ Verifica que MySQL esté corriendo

### "Error: Token inválido"
- ✅ Vuelve a hacer login
- ✅ Verifica que el token no esté vacío

---

## 📝 RESUMEN

1. ✅ Copia 3 archivos PHP a `C:\xampp\htdocs\api\`
2. ✅ Crea BD `sistema_soporte_unificado` usando el script SQL
3. ✅ Inicia XAMPP (Apache + MySQL)
4. ✅ En la app, ingresa usuario: `juan.perez` / contraseña: `mipassword123`
5. ✅ ¡Listo!

Cualquier error que veas en la app, avísame. 🚀
