"""
Dashboard de ausencias en turnos médicos (Medical Appointment No Shows, Kaggle, CC BY-NC-SA 4.0).
Hecho con Pandas y matplotlib. Salida: ../capturas/dashboard/*.png

Uso: python dashboard.py
"""
from pathlib import Path

import numpy as np
import pandas as pd

from tablero_base import recortes, tablero

AQUI = Path(__file__).resolve().parent
SALIDA = AQUI.parent / "capturas" / "dashboard" / "dashboard.png"
P = {"fondo": "#06131E", "panel": "#0C1F2E", "borde": "#18324A", "texto": "#F7FAFC", "suave": "#8FA6BA",
     "acento": "#00B8D9", "acento2": "#14D3B4", "atencion": "#F5B544", "apagado": "#2A4560",
     "titulo": "Outfit", "cuerpo": "Inter", "fuente_etiqueta": "Outfit-ExtraBold.ttf",
     "etiqueta": "#00B8D9", "tinta_etiqueta": "#06131E"}
DIAS = ["lun", "mar", "mié", "jue", "vie", "sáb"]


def pct(v):
    return f"{v:.1f} %".replace(".", ",")


def main():
    d = pd.read_csv(AQUI / "turnos-no-show-vitoria-2016.csv", parse_dates=["ScheduledDay", "AppointmentDay"])
    d = d[d.Age >= 0]
    d["falta"] = d["No-show"].eq("Yes")
    d["dias"] = (d.AppointmentDay.dt.normalize() - d.ScheduledDay.dt.tz_localize(None).dt.normalize().dt.tz_localize("UTC")).dt.days
    d = d[d.dias >= 0]
    tramos = pd.cut(d.dias, [-1, 0, 2, 7, 14, 30, 999], labels=["mismo día", "1–2 días", "3–7", "8–14", "15–30", "+30"])
    por_anticipo = d.groupby(tramos, observed=True).falta.mean() * 100
    largos = d[d.dias >= 3]
    sms = largos.groupby("SMS_received").falta.mean() * 100
    edad = d.groupby(pd.cut(d.Age, [-1, 9, 19, 29, 39, 49, 59, 69, 200],
                            labels=["0–9", "10–19", "20–29", "30–39", "40–49", "50–59", "60–69", "70+"]), observed=True).falta.mean() * 100
    dia = d.groupby(d.AppointmentDay.dt.day_of_week).falta.mean() * 100
    general = d.falta.mean() * 100

    def anticipo(ax, p):
        x = np.arange(len(por_anticipo))
        colores = [p["acento2"] if v < 10 else (p["atencion"] if v > 30 else p["acento"]) for v in por_anticipo]
        ax.bar(x, por_anticipo, color=colores, width=0.62)
        for i, v in enumerate(por_anticipo):
            ax.text(i, v + 1, pct(v), ha="center", fontsize=11, color=p["texto"])
        ax.axhline(general, color=p["suave"], ls="--", lw=1)
        ax.set_xticks(x, por_anticipo.index); ax.set_ylim(0, 40)
        ax.yaxis.set_major_formatter(lambda y, _: f"{y:.0f} %")
        return [(0, por_anticipo.iloc[0] + 6, "Un turno para el mismo día casi nunca se pierde: 4,6 % de ausencia"),
                (5, por_anticipo.iloc[5] + 6, "Con más de un mes de anticipación falta uno de cada tres pacientes")]

    def recordatorio(ax, p):
        vals = [sms.loc[0], sms.loc[1]]
        ax.bar([0, 1], vals, color=[p["apagado"], p["acento"]], width=0.55)
        for i, v in enumerate(vals):
            ax.text(i, v + 1, pct(v), ha="center", fontsize=12, color=p["texto"])
        ax.set_xticks([0, 1], ["sin SMS", "con SMS"]); ax.set_ylim(0, 40)
        ax.yaxis.set_major_formatter(lambda y, _: f"{y:.0f} %")
        return [(1, vals[1] + 7, "Con recordatorio faltan 5 puntos menos: un indicio, no un experimento")]

    def por_edad(ax, p):
        x = np.arange(len(edad))
        ax.plot(x, edad, color=p["acento"], lw=3, marker="o", ms=8)
        ax.fill_between(x, edad, color=p["acento"], alpha=0.12)
        ax.set_xticks(x, edad.index); ax.set_ylim(0, 30)
        ax.yaxis.set_major_formatter(lambda y, _: f"{y:.0f} %")
        i = int(np.argmax(edad.values))
        return [(i, edad.iloc[i] + 3.5, "Entre 10 y 29 años está la mayor ausencia: ahí conviene el recordatorio"),
                (len(edad) - 1, edad.iloc[-1] - 4, "Los mayores de 60 son los que más cumplen")]

    def por_dia(ax, p):
        ax.barh(range(len(dia)), dia.values, color=p["acento"], height=0.6)
        for i, v in enumerate(dia.values):
            ax.text(v + 0.4, i, pct(v), va="center", fontsize=10.5, color=p["texto"])
        ax.set_yticks(range(len(dia)), [DIAS[k] for k in dia.index]); ax.invert_yaxis()
        ax.set_xticks([]); ax.set_xlim(0, 30); ax.grid(False)
        return []

    meta = tablero(SALIDA, P, "TurnosAR · Por qué se pierden los turnos",
                   "Medical Appointment No Shows · 110.521 turnos de salud pública · Vitória (Brasil), abril–junio de 2016",
                   [(f"{len(d):,}".replace(",", "."), "turnos analizados", P["acento"]),
                    (pct(general), "de los pacientes no se presenta", P["atencion"]),
                    (pct(por_anticipo.iloc[-1]), "falta con más de 30 días de anticipación", P["atencion"]),
                    (f"−{sms.loc[0] - sms.loc[1]:.1f} pts".replace(".", ","), "de ausencia con recordatorio por SMS", P["acento2"])],
                   [("Ausencia según anticipación", "% de turnos perdidos según los días entre la reserva y el turno · línea: promedio", anticipo),
                    ("Recordatorio por SMS", "Turnos con 3 días o más de anticipación", recordatorio),
                    ("Ausencia según edad", "% de turnos perdidos por franja de edad", por_edad),
                    ("Por día de la semana", "% de ausencia", por_dia)],
                   "Fuente: Medical Appointment No Shows (Kaggle) · CC BY-NC-SA 4.0 · Hecho con Python, Pandas y matplotlib")
    recortes(SALIDA, meta, ["recorte-anticipacion", "recorte-sms", "recorte-edad", "recorte-dia"], P)
    print(SALIDA)


if __name__ == "__main__":
    main()
