public with sharing class CASController {
public string lang{get;set;}
public String tex{get;set;}

public void init(){
lang=UserInfo.getLanguage();
system.debug('What is value'+lang);
if(lang=='en_US'){
tex='We would like to get your consent to send you emails about products, services, solutions, offers and deals. You may withdraw this consent at any time. To read our privacy statement or to find our contact information, visit the legal section of Quest.com or OneIdentity.com.  Do you agree to receive emails from Quest Software and One Identity as I have described?';
}
if(lang=='fr'){
tex='Nous souhaiterions avoir votre accord pour vous envoyer des emails à propos de nos produits, services, solutions, offres et affaires. Vous pouvez retirer cet accord à tout moment. Pour lire nos engagements en matière de données personnelles ou pour trouver nos coordonnées afin de nous contacter, visitez la section juridique du site Quest.com ou OneIdentity.com. Acceptez-vous de recevoir des email de Quest Software et One Identity tel que décrit ci-dessus ?';
}
}
}