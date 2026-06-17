# Configuración de Android para desarrollo (tráfico HTTP)

Después de correr `flutter create . --platforms=android`, edita estos archivos para que la app
pueda conectarse al backend por `http://` (sin TLS) durante el desarrollo:

## 1. `android/app/src/main/AndroidManifest.xml`

Agrega el permiso de Internet y habilita el tráfico sin cifrar dentro de la etiqueta `<application>`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET"/>

    <application
        android:label="tareas_app"
        android:usesCleartextTraffic="true"
        android:networkSecurityConfig="@xml/network_security_config"
        ...>
        ...
    </application>
</manifest>
```

## 2. `android/app/src/main/res/xml/network_security_config.xml`

Crea este archivo (y la carpeta `xml` si no existe):

```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="true">10.0.2.2</domain>
        <!-- Si pruebas en un dispositivo físico, agrega aquí la IP local de tu máquina -->
        <!-- <domain includeSubdomains="true">192.168.1.50</domain> -->
    </domain-config>
</network-security-config>
```

> En producción, el backend debería exponerse con HTTPS (por ejemplo detrás de un proxy con
> certificado TLS) y esta configuración de cleartext debería eliminarse.
