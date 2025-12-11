import requests
from bs4 import BeautifulSoup
import pandas as pd
import unidecode
import time
from datetime import datetime

# ========================
# CONFIGURACIÓN
# ========================

BASE_URL = "https://www.upsa.edu.bo/home-comunidad-upsa-2/estudiante/graduados/"
YEARS = range(1988, 2025)
TXT_FILE = "graduados_upsa_final.txt"


# ========================
# NORMALIZAR FECHA
# ========================

def normalizar_fecha(fecha):
    if not fecha or fecha.strip() == "":
        return ""

    fecha = fecha.strip()

    # Formato YYYY-MM-DD
    try:
        dt = datetime.strptime(fecha, "%Y-%m-%d")
        return dt.strftime("%Y-%m-%d")
    except:
        pass

    # Formato DD/MM/YYYY
    try:
        dt = datetime.strptime(fecha, "%d/%m/%Y")
        return dt.strftime("%Y-%m-%d")
    except:
        pass

    return ""


# ========================
# MAPEO Carrera → Facultad
# ========================

def carrera_a_facultad(carrera: str) -> str:
    if not carrera:
        return "OTRA"

    c = unidecode.unidecode(carrera).upper().strip()

    # ARQUITECTURA, DISEÑO Y URBANISMO
    if ("ARQUITECTURA" in c or
        "DISENO INDUSTRIAL" in c or
        "DECORACION DE INTERIORES" in c):
        return "ARQUITECTURA, DISEÑO Y URBANISMO"

    # CIENCIAS EMPRESARIALES
    empresariales = [
        "ADMINISTRACION DE EMPRESAS",
        "AUDITORIA Y FINANZAS",
        "COMERCIO INTERNACIONAL",
        "INGENIERIA COMERCIAL",
        "INGENIERIA ECONOMICA",
        "INGENIERIA FINANCIERA",
        "MARKETING Y PUBLICIDAD"
    ]
    if any(x in c for x in empresariales):
        return "CIENCIAS EMPRESARIALES"

    # CIENCIAS JURIDICAS Y SOCIALES
    if "DERECHO" in c:
        return "CIENCIAS JURIDICAS Y SOCIALES"

    # HUMANIDADES, COMUNICACION Y ARTES
    humanidades = [
        "COMUNICACION",
        "DISENO GRAFICO",
        "MODA",
        "PSICOLOGIA"
    ]
    if any(x in c for x in humanidades):
        return "HUMANIDADES, COMUNICACION Y ARTES"

    # INGENIERÍA
    ingenierias = [
        "INGENIERIA",
        "MECATRONICA",
        "ENERGIAS",
        "SISTEMAS",
        "INFORMATICA",
        "CIVIL",
        "INDUSTRIAL"
    ]
    if any(x in c for x in ingenierias):
        return "INGENIERIA"

    return "OTRA"


# ========================
# SCRAPING COMPLETO
# ========================

def scrape():
    registros = []

    session = requests.Session()

    for year in YEARS:
        print(f"Descargando año {year}...")

        params = {"anio": year}

        try:
            resp = session.get(BASE_URL, params=params, timeout=10)
        except Exception as e:
            print(f"Error en año {year}: {e}")
            continue

        if resp.status_code != 200:
            print(f"No se pudo acceder a {year}")
            continue

        soup = BeautifulSoup(resp.text, "html.parser")
        rows = soup.select("table tbody tr")

        if not rows:
            print(f"Sin datos para {year}")
            continue

        for r in rows:
            cols = [c.get_text(strip=True) for c in r.find_all("td")]
            if len(cols) < 4:
                continue

            nombre = cols[0]
            carrera = cols[1]
            fecha = cols[2]
            anio = cols[3]

            registros.append({
                "Nombre": nombre,
                "Carrera": carrera,
                "FechaDefensa": fecha,
                "Anio": anio
            })

        time.sleep(0.3)

    return registros


# ========================
# LIMPIEZA Y NORMALIZACIÓN
# ========================

def limpiar(registros):

    df = pd.DataFrame(registros)

    # Nombre / Carrera limpias
    df["Nombre"] = df["Nombre"].astype(str).str.strip().str.title()
    df["Carrera"] = df["Carrera"].astype(str).str.strip().str.title()

    # Año numérico
    df["Anio"] = pd.to_numeric(df["Anio"], errors="coerce").astype("Int64")

    # Fecha normalizada
    df["FechaDefensa"] = df["FechaDefensa"].apply(normalizar_fecha)

    # Facultad
    df["Facultad"] = df["Carrera"].apply(carrera_a_facultad)

    # Orden columnas
    df = df[["Nombre", "Carrera", "FechaDefensa", "Anio", "Facultad"]]

    return df


# ========================
# GUARDAR EN TXT
# ========================

def guardar_txt(df):
    with open(TXT_FILE, "w", encoding="utf-8") as f:
        for _, row in df.iterrows():
            fecha = row["FechaDefensa"].replace("-", "") if row["FechaDefensa"] else ""

            linea = (
                f"{row['Nombre']}|"
                f"{row['Carrera']}|"
                f"{fecha}|"
                f"{row['Anio']}|"
                f"{row['Facultad']}\n"
            )
            f.write(linea)

    print(f"Archivo final generado: {TXT_FILE}")


# ========================
# MAIN
# ========================

if __name__ == "__main__":
    data = scrape()
    print(f"Total registros crudos: {len(data)}")

    df_final = limpiar(data)

    guardar_txt(df_final)

    print("Proceso terminado correctamente.")
