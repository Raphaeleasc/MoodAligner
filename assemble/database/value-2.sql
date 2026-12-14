INSERT INTO emotion (nom, description, valence, activation) VALUES
('Joie', 'Émotion positive caractérisée par le bonheur et le plaisir.', 0.850, 0.750),
('Tristesse', 'Émotion négative associée à la perte et au découragement.', -0.800, -0.500),
('Colère', 'Émotion négative intense liée à la frustration.', -0.850, 0.900),
('Peur', 'Émotion négative liée à une menace ou un danger.', -0.900, 0.850),
('Sérénité', 'État de calme et de bien-être intérieur.', 0.700, -0.750),
('Excitation', 'État positif de forte stimulation et d enthousiasme.', 0.900, 0.950),
('Dégoût', 'Émotion négative de rejet ou de répulsion.', -0.900, 0.300),
('Surprise', 'Émotion provoquée par un événement inattendu.', 0.200, 0.850),
('Fatigue', 'État de faible énergie et de lassitude.', -0.300, -0.850),
('Amour', 'Émotion positive liée à l attachement et à l affection.', 0.950, 0.400);

-- Contenus de type musique
INSERT INTO contenu
(type_contenu, titre, description, valence_cible, activation_cible)
VALUES
('musique', 'Happy', 'Musique joyeuse et énergique.', 0.900, 0.850),
('musique', 'Someone Like You', 'Ballade mélancolique et émotionnelle.', -0.800, -0.600),
('musique', 'Eye of the Tiger', 'Musique motivante et énergique.', 0.750, 0.950),
('musique', 'The Sound of Silence', 'Musique introspective et mélancolique.', -0.650, -0.750),
('musique', 'Weightless', 'Musique relaxante et apaisante.', 0.600, -0.950),
('musique', 'Thunderstruck', 'Musique intense et puissante.', 0.650, 0.950),
('musique', 'Mad World', 'Musique sombre et triste.', -0.900, -0.450),
('musique', 'Experience', 'Musique instrumentale intense et émouvante.', 0.200, 0.700),
('musique', 'Clair de Lune', 'Musique douce et contemplative.', 0.650, -0.850),
('musique', 'Titanium', 'Musique énergique et inspirante.', 0.850, 0.900);
-- Sous-table musiques
INSERT INTO musiques (id_contenu, url_audio, artiste)
SELECT id_contenu, url_audio, artiste
FROM (
    VALUES
    ('Happy', 'audio/happy.mp3', 'Pharrell Williams'),
    ('Someone Like You', 'audio/someone-like-you.mp3', 'Adele'),
    ('Eye of the Tiger', 'audio/eye-of-the-tiger.mp3', 'Survivor'),
    ('The Sound of Silence', 'audio/sound-of-silence.mp3', 'Simon & Garfunkel'),
    ('Weightless', 'audio/weightless.mp3', 'Marconi Union'),
    ('Thunderstruck', 'audio/thunderstruck.mp3', 'AC/DC'),
    ('Mad World', 'audio/mad-world.mp3', 'Gary Jules'),
    ('Experience', 'audio/experience.mp3', 'Ludovico Einaudi'),
    ('Clair de Lune', 'audio/clair-de-lune.mp3', 'Claude Debussy'),
    ('Titanium', 'audio/titanium.mp3', 'David Guetta ft. Sia')
) AS t(titre, url_audio, artiste)
JOIN contenu c ON c.titre = t.titre
WHERE c.type_contenu = 'musique';
INSERT INTO contenu
(type_contenu, titre, description, valence_cible, activation_cible)
VALUES
('citation', 'Le bonheur est un choix', 'Citation sur le bonheur.', 0.850, 0.500),
('citation', 'Les jours difficiles', 'Citation sur la tristesse et les épreuves.', -0.750, -0.500),
('citation', 'La force intérieure', 'Citation sur le courage.', 0.750, 0.850),
('citation', 'Le temps apaise', 'Citation sur la patience et la sérénité.', 0.650, -0.700),
('citation', 'Ne jamais abandonner', 'Citation motivante.', 0.900, 0.950),
('citation', 'La solitude', 'Citation introspective.', -0.650, -0.700),
('citation', 'Oser changer', 'Citation sur le changement et l audace.', 0.700, 0.750),
('citation', 'La beauté du présent', 'Citation sur la pleine conscience.', 0.850, -0.400),
('citation', 'Traverser la peur', 'Citation sur le dépassement de soi.', 0.400, 0.900),
('citation', 'L amour véritable', 'Citation sur l affection.', 0.950, 0.350);
INSERT INTO citations (id_contenu, texte, auteur)
SELECT id_contenu, texte, auteur
FROM (
    VALUES
    ('Le bonheur est un choix', 'Le bonheur dépend de notre manière de regarder le monde.', 'Anonyme'),
    ('Les jours difficiles', 'Même les nuits les plus sombres prennent fin.', 'Victor Hugo'),
    ('La force intérieure', 'Ce qui ne nous tue pas nous rend plus forts.', 'Friedrich Nietzsche'),
    ('Le temps apaise', 'Le temps est le meilleur remède aux blessures.', 'Anonyme'),
    ('Ne jamais abandonner', 'Le succès, c est tomber sept fois et se relever huit.', 'Proverbe japonais'),
    ('La solitude', 'La solitude est parfois le prix de la liberté.', 'Anonyme'),
    ('Oser changer', 'Soyez le changement que vous voulez voir dans le monde.', 'Mahatma Gandhi'),
    ('La beauté du présent', 'Hier est derrière nous, demain est un mystère.', 'Anonyme'),
    ('Traverser la peur', 'Le courage n est pas l absence de peur.', 'Nelson Mandela'),
    ('L amour véritable', 'Aimer, c est trouver sa richesse hors de soi.', 'Alain')
) AS t(titre, texte, auteur)
JOIN contenu c ON c.titre = t.titre
WHERE c.type_contenu = 'citation';
INSERT INTO contenu
(type_contenu, titre, description, valence_cible, activation_cible)
VALUES
('image', 'Coucher de soleil', 'Paysage chaleureux et apaisant.', 0.850, -0.300),
('image', 'Orage violent', 'Paysage sombre et menaçant.', -0.750, 0.850),
('image', 'Forêt paisible', 'Forêt calme et naturelle.', 0.750, -0.850),
('image', 'Ville nocturne', 'Ville illuminée et dynamique.', 0.500, 0.850),
('image', 'Paysage pluvieux', 'Paysage mélancolique.', -0.650, -0.450),
('image', 'Fleurs colorées', 'Composition florale joyeuse.', 0.900, 0.200),
('image', 'Volcan en éruption', 'Scène naturelle intense.', -0.200, 0.950),
('image', 'Mer calme', 'Étendue maritime relaxante.', 0.800, -0.900),
('image', 'Rue abandonnée', 'Décor urbain inquiétant.', -0.850, 0.300),
('image', 'Feu de cheminée', 'Ambiance chaleureuse et réconfortante.', 0.850, -0.700);
INSERT INTO images (id_contenu, url_image)
SELECT id_contenu, url_image
FROM (
    VALUES
    ('Coucher de soleil', 'images/coucher-soleil.jpg'),
    ('Orage violent', 'https://images.rtl.fr/~c/770v513/rtl/www/1362355-la-foudre-lors-d-un-violent-orage-illustration.jpg'),
    ('Forêt paisible', 'images/foret.jpg'),
    ('Ville nocturne', 'images/ville-nocturne.jpg'),
    ('Paysage pluvieux', 'images/pluie.jpg'),
    ('Fleurs colorées', 'images/fleurs.jpg'),
    ('Volcan en éruption', 'images/volcan.jpg'),
    ('Mer calme', 'images/mer.jpg'),
    ('Rue abandonnée', 'images/rue-abandonnee.jpg'),
    ('Feu de cheminée', 'images/cheminee.jpg')
) AS t(titre, url_image)
JOIN contenu c ON c.titre = t.titre
WHERE c.type_contenu = 'image';
