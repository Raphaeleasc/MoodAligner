// Script front-end de liaison entre index.html et le serveur Python :
// - récupère l'émotion et le format choisis au clic sur "Voir ma suggestion"
// - affiche la carte recommandée et envoie les retours (Utile / Pas utile) à l'API

document.addEventListener("DOMContentLoaded", () => {
    const valider = document.getElementById("valider");
    const contenuSection = document.getElementById("contenu");
    if (!valider || !contenuSection) return;

    const resultat = document.createElement("div");
    resultat.id = "resultat-algo";
    contenuSection.appendChild(resultat);

    const style = document.createElement("style");
    style.textContent = `
        #resultat-algo { margin-top: 24px; display: flex; flex-direction: column; gap: 14px; }
        .carte-reco { background: #efe5d8; border: 1px solid #e0d3c2; border-radius: 18px; padding: 18px; text-align: left; }
        .carte-reco h3 { margin: 0 0 8px; font-family: "Times New Roman", serif; font-weight: normal; font-size: 22px; }
        .carte-reco p { margin: 0 0 8px; font-size: 14px; }
        .carte-reco img { width: 100%; border-radius: 12px; margin-top: 8px; }
        .carte-reco audio { width: 100%; margin-top: 8px; }
        .avis-btns { display: flex; gap: 8px; margin-top: 12px; }
        .avis-btns button { padding: 6px 14px; border: 1px solid #3b2f2a; border-radius: 999px; background: transparent; color: #3b2f2a; cursor: pointer; font: inherit; font-size: 13px; }
        .avis-btns button:hover { background: #3b2f2a; color: #f6efe6; }
    `;
    document.head.appendChild(style);

    document.querySelectorAll(".quart, #centre").forEach(el => {
        el.addEventListener("click", () => { resultat.innerHTML = ""; });
    });

    function ajouter(parent, balise, texte) {
        const element = document.createElement(balise);
        element.textContent = texte;
        parent.appendChild(element);
        return element;
    }

    function afficherMessage(texte) {
        resultat.innerHTML = "";
        const carte = document.createElement("div");
        carte.className = "carte-reco";
        ajouter(carte, "p", texte);
        resultat.appendChild(carte);
    }

    valider.addEventListener("click", async () => {
        const quart = document.querySelector(".quart.ouvert")?.id || "";
        const format = document.getElementById("format-choisi")?.textContent.trim().toLowerCase() || "";

        let data;
        try {
            const res = await fetch(`/api/recommander?emotion=${encodeURIComponent(quart)}&format=${encodeURIComponent(format)}`);
            data = await res.json();
        } catch (erreur) {
            afficherMessage("Impossible de joindre le serveur.");
            return;
        }
        if (!data.ok) {
            afficherMessage(data.erreur || "Le serveur n'a pas pu répondre.");
            return;
        }

        resultat.innerHTML = "";
        data.contenus.forEach(item => {
            const carte = document.createElement("div");
            carte.className = "carte-reco";

            ajouter(carte, "h3", item.titre);
            if (item.type_contenu === "musique") {
                ajouter(carte, "p", item.artiste);
                const audio = document.createElement("audio");
                audio.controls = true;
                audio.src = item.url_audio;
                carte.appendChild(audio);
            } else if (item.type_contenu === "citation") {
                ajouter(carte, "p", "« " + item.texte + " »");
                ajouter(ajouter(carte, "p", ""), "em", item.auteur);
            } else if (item.type_contenu === "image") {
                const image = document.createElement("img");
                image.src = item.url_image;
                image.alt = item.titre;
                carte.appendChild(image);
            }

            const btns = document.createElement("div");
            btns.className = "avis-btns";

            const oui = document.createElement("button");
            oui.textContent = "Utile";
            oui.onclick = () => envoyerFeedback(item.id_contenu, data.emotion, true, btns);

            const non = document.createElement("button");
            non.textContent = "Pas utile";
            non.onclick = () => envoyerFeedback(item.id_contenu, data.emotion, false, btns);

            btns.append(oui, non);
            carte.appendChild(btns);
            resultat.appendChild(carte);
        });
    });

    async function envoyerFeedback(id_contenu, emotion, est_utile, btns) {
        try {
            const res = await fetch("/api/feedback", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ id_contenu, emotion, est_utile })
            });
            if (!res.ok) throw new Error();
            btns.innerHTML = "<small>Merci !</small>";
        } catch (erreur) {
            btns.innerHTML = "<small>Avis non enregistré, réessayez.</small>";
        }
    }
});
