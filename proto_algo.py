from random import *

def choix_contenu(emotion) :
    """Renvoie un tableau contenant le contenu à proposer à l'utilisateur
        :param emotion: l'émotion saisie par l'utilisateur.
        :type nom: str
        :returns: tableau contenant un contenu de chaque type 
    """
    
    if emotion == "anxiete" :                             #tab_anxiete est un tableau contenant tous
        return tab_anxiete[randint(0,len(tab_anxiete))]   #les contenus de la BD déstinés à l'anxiété
    
    elif emotion == "enthousiasme" :                         #tab_enthousiasme est un tableau contenant tous les contenus
        return tab_enthousiasme[randint(0,len(tab_enthousiasme))]   #de la BD déstinés à l'enthousiasme

    elif emotion == "deprime" :                           #tab_deprime est un tableau contenant tous 
        return tab_deprime[randint(0,len(tab_deprime))]   #les contenus de la BD déstinés à la déprime
                                                   
    else : #On part du principe qu'il ne peut pas y avoir d'erreur dans la saisie de l'émotion attendu qu'on clique sur une roue
        return tab_confort[randint(0,len(tab_confort))]   #tab_confort est un tableau contenant tous 
                                                          #les contenus de la BD déstinés à au confort
    
    

tab_anxiete = ["musique joyeuse", "citation optimiste", "image apaisante"]    

choix_contenu("anxiete")