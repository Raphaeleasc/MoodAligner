# Serveur web local qui relie l'interface HTML/JS, la base PostgreSQL et proto_algo.py
# Routes disponibles :
#   GET  /                 -> sert index.html en injectant liaison.js
#   GET  /api/recommander  -> charge les contenus depuis PostgreSQL et appelle proto_algo.choix_contenu()
#   POST /api/feedback     -> enregistre l'avis (Utile / Pas utile) dans la table feedback

from http.server import HTTPServer, SimpleHTTPRequestHandler
from urllib.parse import urlparse, parse_qs
import json
import os
import proto_algo

try:
    import psycopg2 as pg
except ImportError:
    import psycopg as pg

PORT = int(os.environ.get("PORT", 8000))
DOSSIER = os.path.dirname(os.path.abspath(__file__))

DB_CONFIG = {
    "host": os.environ.get("DB_HOST", "127.0.0.1"),
    "port": int(os.environ.get("DB_PORT", 5432)),
    "dbname": os.environ.get("DB_NAME", "Moodaligner"),
    "user": os.environ.get("DB_USER", "Moodaligner"),
    "password": os.environ.get("DB_PASSWORD", "Moodaligner"),
}

CIBLES = {
    "enthousiasme": (0.7, 0.7),
    "confort": (0.7, -0.7),
    "deprime": (-0.7, -0.7),
    "anxiete": (-0.7, 0.7),
}

NOM_EMOTION_BDD = {
    "enthousiasme": "Excitation",
    "confort": "Sérénité",
    "deprime": "Tristesse",
    "anxiete": "Peur",
}


def connecter_bdd():
    return pg.connect(**DB_CONFIG)


def charger_contenus_bdd():
    requete = """
        SELECT c.id_contenu, c.type_contenu, c.titre, c.valence_cible, c.activation_cible,
               m.url_audio, m.artiste,
               ci.texte, ci.auteur,
               i.url_image
        FROM contenu c
        LEFT JOIN musiques m ON c.id_contenu = m.id_contenu
        LEFT JOIN citations ci ON c.id_contenu = ci.id_contenu
        LEFT JOIN images i ON c.id_contenu = i.id_contenu
    """
    with connecter_bdd() as conn:
        with conn.cursor() as cur:
            cur.execute(requete)
            lignes = cur.fetchall()

    items = [
        {
            "id_contenu": r[0],
            "type_contenu": r[1],
            "titre": r[2],
            "valence": float(r[3]),
            "activation": float(r[4]),
            "url_audio": r[5],
            "artiste": r[6],
            "texte": r[7],
            "auteur": r[8],
            "url_image": r[9],
        }
        for r in lignes
    ]

    tableaux = {}
    for emo, (vc, ac) in CIBLES.items():
        par_type = {}
        for t in ("musique", "citation", "image"):
            dans_quart = [
                x for x in items
                if x["type_contenu"] == t
                and (x["valence"] >= 0) == (vc >= 0)
                and (x["activation"] >= 0) == (ac >= 0)
            ]
            if not dans_quart:
                dans_quart = sorted(
                    [x for x in items if x["type_contenu"] == t],
                    key=lambda x: (x["valence"] - vc) ** 2 + (x["activation"] - ac) ** 2,
                )[:2]
            par_type[t] = dans_quart

        nb = max(len(par_type["musique"]), len(par_type["citation"]), len(par_type["image"]))
        tableaux[emo] = [
            [
                par_type["musique"][i % len(par_type["musique"])],
                par_type["citation"][i % len(par_type["citation"])],
                par_type["image"][i % len(par_type["image"])],
            ]
            for i in range(nb)
        ]

    proto_algo.tab_enthousiasme = tableaux["enthousiasme"]
    proto_algo.tab_confort = tableaux["confort"]
    proto_algo.tab_deprime = tableaux["deprime"]
    proto_algo.tab_anxiete = tableaux["anxiete"]


def enregistrer_feedback_bdd(id_contenu, emotion, est_utile):
    nom_emo = NOM_EMOTION_BDD.get(emotion)
    with connecter_bdd() as conn:
        with conn.cursor() as cur:
            id_emotion = None
            if nom_emo:
                cur.execute("SELECT id_emotion FROM emotion WHERE nom = %s", (nom_emo,))
                row = cur.fetchone()
                if row:
                    id_emotion = row[0]

            cur.execute(
                "INSERT INTO feedback (id_contenu, id_emotion, est_utile) VALUES (%s, %s, %s)",
                (id_contenu, id_emotion, est_utile),
            )
        conn.commit()


def appeler_algo(emotion):
    for _ in range(50):
        try:
            return proto_algo.choix_contenu(emotion)
        except IndexError:
            pass
    return None


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DOSSIER, **kwargs)

    def json_response(self, code, data):
        body = json.dumps(data, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        url = urlparse(self.path)

        if url.path in ("/", "/index.html"):
            chemin = os.path.join(DOSSIER, "index.html")
            if not os.path.exists(chemin):
                chemin = os.path.join(DOSSIER, "index (1).html")

            with open(chemin, "r", encoding="utf-8") as f:
                html = f.read()

            if "liaison.js" not in html:
                html = html.replace("</body>", '    <script src="liaison.js"></script>\n</body>')

            page = html.encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(page)))
            self.end_headers()
            self.wfile.write(page)
            return

        if url.path == "/api/recommander":
            params = parse_qs(url.query)
            quart = params.get("emotion", [""])[0].strip().lower()
            fmt = params.get("format", [""])[0].strip().lower()

            mapping = {
                "anxiété": "anxiete",
                "anxiete": "anxiete",
                "enthousiasm": "enthousiasme",
                "enthousiasme": "enthousiasme",
                "déprime": "deprime",
                "deprime": "deprime",
                "confort": "confort",
            }

            if quart not in mapping:
                self.json_response(400, {"ok": False, "erreur": "Émotion inconnue"})
                return

            try:
                charger_contenus_bdd()
            except Exception as err:
                print(f"[BDD] Erreur : {err}")
                self.json_response(500, {"ok": False, "erreur": "Connexion PostgreSQL impossible"})
                return

            emotion_algo = mapping[quart]
            contenus = appeler_algo(emotion_algo)
            if contenus is None:
                self.json_response(500, {"ok": False, "erreur": "L'algorithme n'a pas pu choisir de contenu"})
                return

            filtres = [c for c in contenus if c["type_contenu"] == fmt]
            resultat = filtres if filtres else contenus[:1]

            print(f"[ALGO] {emotion_algo} ({fmt or 'tous'}) -> {[c['titre'] for c in resultat]}")
            self.json_response(200, {"ok": True, "emotion": emotion_algo, "contenus": resultat})
            return

        super().do_GET()

    def do_POST(self):
        if urlparse(self.path).path == "/api/feedback":
            taille = int(self.headers.get("Content-Length", 0))
            try:
                data = json.loads(self.rfile.read(taille).decode("utf-8")) if taille else {}
            except ValueError:
                self.json_response(400, {"ok": False, "erreur": "JSON invalide"})
                return

            id_contenu = data.get("id_contenu")
            emotion = data.get("emotion")
            est_utile = bool(data.get("est_utile"))

            try:
                enregistrer_feedback_bdd(id_contenu, emotion, est_utile)
            except Exception as err:
                print(f"[BDD] Erreur feedback : {err}")
                self.json_response(500, {"ok": False, "erreur": "Impossible d'enregistrer le retour"})
                return

            print(f"[FEEDBACK BDD] contenu={id_contenu} emotion={emotion} utile={est_utile}")
            self.json_response(201, {"ok": True})
            return

        self.json_response(404, {"ok": False})


if __name__ == "__main__":
    charger_contenus_bdd()
    print(f"Serveur connecté à PostgreSQL : http://localhost:{PORT}")
    HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
