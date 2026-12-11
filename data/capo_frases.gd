class_name CapoFrases
extends RefCounted
## Lo que dicen los Capos mientras jugás (con balbuceo, sin voz real). Cada frase va en
## [español, inglés, portugués]. Marcas dentro del texto:
##   ~~texto~~  se le escapa y lo tacha (se ve tachado y borroso)
##   *texto*    un gesto, no una palabra (se ve en gris)
## Momentos:
##   intro      cuando se sienta
##   azar       charla suelta mientras pensás
##   jugada     después de una jugada común
##   grande     después de una jugada que pega fuerte
##   de_una     cuando le ganás con una sola jugada
##   habilidad  cuando su regla te muerde (o mete mano en tus fichas)
##   gana       cuando le ganás vos
##   pierde     cuando perdés vos
## Vive fuera de src/ a propósito: trae sus propias traducciones y no pasa por textos.csv.

## Voz de cada Capo: [timbre, tono, vocales que usa]. Timbres: voz, zumbido, susurro.
const VOCES := {
	"el_mudo": ["voz", 0.8, "m"],
	"la_viuda": ["voz", 1.15, "aeo"],
	"el_manco": ["voz", 0.9, "aeiou"],
	"el_tuerto": ["voz", 0.75, "aou"],
	"el_avaro": ["voz", 1.05, "eiu"],
	"el_tahur": ["voz", 0.95, "aeo"],
	"la_sombra": ["susurro", 0.8, "aou"],
	"el_cobrador": ["voz", 0.85, "aeo"],
	"el_rencoroso": ["voz", 0.7, "aeu"],
	"el_cura": ["voz", 0.9, "aeiou"],
	"la_bruja": ["susurro", 1.35, "ei"],
	"el_borracho": ["voz", 0.72, "aou"],
	"el_comisario": ["voz", 0.68, "aeo"],
	"la_duquesa": ["voz", 1.3, "aei"],
	"el_mozo": ["voz", 1.0, "aeio"],
	"el_patron": ["voz", 0.6, "aou"],
	"el_gringo": ["voz", 0.95, "eiu"],
	"la_monja": ["voz", 1.4, "aei"],
	"el_zurdo": ["voz", 1.0, "aeo"],
	"el_apurado": ["voz", 1.25, "aeiou"],
	"el_sordo": ["voz", 0.8, "ao"],
	"el_ciego": ["voz", 0.75, "aeo"],
	"la_gitana": ["voz", 1.2, "aeiou"],
	"el_viejo": ["voz", 0.62, "aeo"],
	"el_payador": ["voz", 0.9, "aeiou"],
	"la_heladera": ["zumbido", 0.62, "iu"],
	"el_doctor": ["voz", 0.85, "aeiou"],
	"el_contrabandista": ["susurro", 0.95, "aeo"],
	"el_carterista": ["susurro", 1.15, "ei"],
	"el_barajador": ["voz", 1.1, "aeiou"],
	"el_ilusionista": ["voz", 0.95, "aeiou"],
	"el_escribano": ["voz", 0.8, "eiu"],
	"el_albanil": ["voz", 0.78, "aeo"],
	"el_barrendero": ["voz", 0.9, "aou"],
}

const FRASES := {
	"el_mudo": {
		"intro": [["*te saluda con la cabeza*", "*nods at you*", "*te cumprimenta com a cabeça*"]],
		"azar": [
			["...", "...", "..."],
			["*tamborilea los dedos sobre la mesa*", "*drums his fingers on the table*", "*tamborila os dedos na mesa*"],
			["Mmh.", "Mmh.", "Mmh."],
			["*señala el reloj*", "*points at the clock*", "*aponta para o relógio*"],
			["*se rasca la oreja*", "*scratches his ear*", "*coça a orelha*"],
			["*hace como que bosteza*", "*fakes a yawn*", "*finge um bocejo*"],
			["Mmmmmh...", "Mmmmmh...", "Mmmmmh..."],
			["*te mira fijo sin parpadear*", "*stares at you without blinking*", "*te encara sem piscar*"],
		],
		"jugada": [
			["*levanta una ceja*", "*raises an eyebrow*", "*levanta uma sobrancelha*"],
			["Mm.", "Mm.", "Mm."],
			["*anota algo en una servilleta*", "*writes something on a napkin*", "*anota algo num guardanapo*"],
		],
		"grande": [
			["¡MMH!", "MMH!", "MMH!"],
			["*se le cae el escarbadientes*", "*drops his toothpick*", "*deixa cair o palito*"],
		],
		"de_una": [["*aplaude despacito, tres veces*", "*claps slowly, three times*", "*aplaude devagar, três vezes*"]],
		"habilidad": [
			["*señala tu doble y niega con el dedo*", "*points at your double and wags a finger*", "*aponta para sua dupla e balança o dedo*"],
			["*hace el gesto de 'nada'*", "*makes a 'zero' gesture*", "*faz o gesto de 'nada'*"],
		],
		"gana": [
			["~~*hace señas muy groseras*~~ *sonríe y te da la mano*", "~~*makes very rude gestures*~~ *smiles and shakes your hand*", "~~*faz gestos muito grosseiros*~~ *sorri e aperta sua mão*"],
			["*se levanta y se va sin decir nada (como siempre)*", "*gets up and leaves without a word (as usual)*", "*levanta e vai embora sem dizer nada (como sempre)*"],
		],
		"pierde": [
			["*te da una palmadita en el hombro*", "*pats you on the shoulder*", "*dá um tapinha no seu ombro*"],
			["Mmh-mmh.", "Mmh-mmh.", "Mmh-mmh."],
		],
	},
	"la_viuda": {
		"intro": [["Sentate. La silla era de mi difunto.", "Sit down. That chair was my late husband's.", "Senta. A cadeira era do meu falecido."]],
		"azar": [
			["Mi marido también pensaba mucho. Así le fue.", "My husband also thought a lot. Look where it got him.", "Meu marido também pensava muito. Deu no que deu."],
			["El negro me queda bien, ¿no?", "Black suits me, doesn't it?", "O preto me cai bem, não?"],
			["Los seis me traen malos recuerdos.", "Sixes bring back bad memories.", "Os seis me trazem más lembranças."],
			["¿Te conté cómo enviudé? Mejor no.", "Did I tell you how I became a widow? Better not.", "Já te contei como fiquei viúva? Melhor não."],
			["Tomate tu tiempo. Yo tengo toda la eternidad.", "Take your time. I have all of eternity.", "Leve o tempo que quiser. Eu tenho a eternidade."],
			["Ay, este bar... acá lo conocí.", "Oh, this bar... this is where I met him.", "Ai, este bar... foi aqui que o conheci."],
			["Hmm. Huele a flores de velorio.", "Hmm. Smells like funeral flowers.", "Hmm. Cheiro de flor de velório."],
			["El seguro de vida pagó bien, querido.", "The life insurance paid well, dear.", "O seguro de vida pagou bem, querido."],
		],
		"jugada": [
			["Qué tierno.", "How sweet.", "Que fofo."],
			["Mi difunto jugaba igualito.", "My late husband played just like that.", "Meu falecido jogava igualzinho."],
			["Mm. Podría ser peor.", "Mm. Could be worse.", "Hum. Podia ser pior."],
		],
		"grande": [
			["¡Ay! Me hiciste acordar a la herencia.", "Oh! That reminds me of the inheritance.", "Ai! Me lembrou da herança."],
			["Cuidado, que así empezó mi marido.", "Careful, that's how my husband started.", "Cuidado, foi assim que meu marido começou."],
		],
		"de_una": [["Así, de golpe. Como se fue él.", "Just like that, all at once. Like he went.", "Assim, de repente. Como ele se foi."]],
		"habilidad": [
			["Ese seis no cuenta, querido. Que en paz descanse.", "That six doesn't count, dear. Rest in peace.", "Esse seis não conta, querido. Descanse em paz."],
			["Los seis, al cementerio.", "Sixes go to the cemetery.", "Os seis vão pro cemitério."],
		],
		"gana": [
			["Me ganaste. Voy a llorar un poquito y vuelvo.", "You beat me. I'll go cry a little and be back.", "Você ganhou. Vou chorar um pouquinho e já volto."],
			["~~Te voy a hacer lo mismo que a mi marido~~ Felicitaciones, querido.", "~~I'll do to you what I did to my husband~~ Congratulations, dear.", "~~Vou fazer com você o mesmo que fiz com meu marido~~ Parabéns, querido."],
		],
		"pierde": [
			["Tranquilo. Te voy a recordar con cariño.", "Don't worry. I'll remember you fondly.", "Calma. Vou lembrar de você com carinho."],
			["Otro más para la colección.", "Another one for the collection.", "Mais um para a coleção."],
		],
	},
	"el_manco": {
		"intro": [["Con una mano te gano. Con las dos, ni te cuento.", "I can beat you with one hand. With two, don't even ask.", "Com uma mão eu te ganho. Com duas, nem te conto."]],
		"azar": [
			["¿Me alcanzás el vaso? Gracias.", "Pass me the glass? Thanks.", "Me passa o copo? Valeu."],
			["Dos fichas por vez, pibe. No seas angurriento.", "Two tiles at a time, kid. Don't be greedy.", "Duas peças por vez, garoto. Não seja guloso."],
			["Una mano lava la otra. Bueno, la mía no.", "One hand washes the other. Well, not mine.", "Uma mão lava a outra. Bom, a minha não."],
			["Aplaudir me cuesta, pero lo intento.", "Clapping is hard for me, but I try.", "Aplaudir é difícil pra mim, mas eu tento."],
			["Dame una mano... no, en serio.", "Give me a hand... no, seriously.", "Me dá uma mão... não, sério."],
			["Mano a mano, nomás.", "Just you and me, hand to hand.", "Mano a mano, só isso."],
			["¿Viste que te sobra un turno? De nada.", "See that extra turn? You're welcome.", "Viu que sobrou um turno? De nada."],
			["El que mucho abarca, poco aprieta.", "Grasp all, lose all.", "Quem tudo quer, nada tem."],
		],
		"jugada": [
			["Dos fichitas. Bien.", "Two little tiles. Good.", "Duas pecinhas. Boa."],
			["Eso lo hago yo con el codo.", "I can do that with my elbow.", "Isso eu faço com o cotovelo."],
			["Mm, prolijito.", "Mm, neat.", "Hum, caprichado."],
		],
		"grande": [
			["¡Pará! Eso fue de dos manos.", "Whoa! That was a two-handed play.", "Para! Isso foi jogada de duas mãos."],
			["Me dejaste con la boca abierta. Y la mano también.", "You left my jaw open. My hand too.", "Fiquei de boca aberta. E de mão também."],
		],
		"de_una": [["¡De una! Y yo que ni había levantado la mano.", "In one go! And I hadn't even raised my hand.", "De uma vez! E eu nem tinha levantado a mão."]],
		"habilidad": [
			["Dos y no más, ¿estamos?", "Two and no more, got it?", "Duas e mais nada, combinado?"],
			["Más de dos no entra en la mano.", "More than two won't fit in the hand.", "Mais de duas não cabem na mão."],
		],
		"gana": [
			["Bueno, te doy la mano. La que me queda.", "Fine, I'll shake your hand. The one I have left.", "Tá bom, te dou a mão. A que sobrou."],
			["Me ganaste mano a mano. Respeto.", "You beat me fair and square. Respect.", "Você me ganhou mano a mano. Respeito."],
		],
		"pierde": [
			["¿Viste? Con una sola alcanzó.", "See? One was enough.", "Viu? Uma só bastou."],
			["Te gané con una mano atada... bueno, no atada.", "I beat you with one hand tied... well, not tied.", "Te ganhei com uma mão amarrada... bom, não amarrada."],
		],
	},
	"el_tuerto": {
		"intro": [["Te tengo en la mira. En la mitad de la mira.", "I've got you in my sights. Half of them.", "Te tenho na mira. Na metade da mira."]],
		"azar": [
			["Por la izquierda no veo nada. Así que no se juega.", "I can't see a thing on the left. So nobody plays there.", "Do lado esquerdo não vejo nada. Então ninguém joga lá."],
			["¿Me estás guiñando el ojo? Yo también. Siempre.", "Are you winking at me? Me too. Always.", "Tá piscando pra mim? Eu também. Sempre."],
			["Ojo por ojo... ya pagué.", "An eye for an eye... I already paid.", "Olho por olho... já paguei."],
			["El parche es de seda, eh. Importado.", "The patch is silk, you know. Imported.", "O tapa-olho é de seda, viu. Importado."],
			["En el país de los ciegos, el tuerto es el capo.", "In the land of the blind, the one-eyed man is the boss.", "Em terra de cego, quem tem um olho é o chefão."],
			["Derecha. Siempre a la derecha.", "Right. Always to the right.", "Direita. Sempre pra direita."],
			["Te estoy mirando. Con el bueno.", "I'm watching you. With the good one.", "Tô te olhando. Com o bom."],
			["No me hagas pestañear, que me quedo a oscuras.", "Don't make me blink, I'll go dark.", "Não me faz piscar, que eu fico no escuro."],
		],
		"jugada": [
			["Vi eso. A medias, pero lo vi.", "I saw that. Half of it, but I saw it.", "Vi isso. Pela metade, mas vi."],
			["Bien a la derecha. Así me gusta.", "Nicely to the right. That's how I like it.", "Bem à direita. Assim que eu gosto."],
			["Hmm. No le pierdo el ojo.", "Hmm. I'm keeping an eye on that.", "Hmm. Tô de olho nisso."],
		],
		"grande": [
			["¡Se me cayó el parche!", "My patch fell off!", "Meu tapa-olho caiu!"],
			["Eso no lo vi venir. Literalmente.", "Didn't see that coming. Literally.", "Essa eu não vi chegando. Literalmente."],
		],
		"de_una": [["Parpadeé y ya estaba.", "I blinked and it was over.", "Pisquei e já era."]],
		"habilidad": [
			["A la izquierda no, que no veo.", "Not on the left, I can't see.", "Na esquerda não, que eu não vejo."],
			["Ese lado no existe para mí.", "That side doesn't exist for me.", "Esse lado não existe pra mim."],
		],
		"gana": [
			["Me ganaste. No lo vi venir, como todo.", "You beat me. Didn't see it coming, like everything.", "Você ganhou. Não vi chegando, como sempre."],
			["~~Te voy a sacar los dos ojos~~ Buen ojo, amigo.", "~~I'm gonna take both your eyes~~ Good eye, friend.", "~~Vou arrancar seus dois olhos~~ Bom olho, amigo."],
		],
		"pierde": [
			["Lo vi clarito. Con un ojo me alcanzó.", "Saw it clearly. One eye was enough.", "Vi claramente. Um olho bastou."],
			["Ojo la próxima.", "Watch out next time.", "Olho aberto na próxima."],
		],
	},
	"el_avaro": {
		"intro": [["Sentate. La silla se cobra aparte.", "Sit down. The chair costs extra.", "Senta. A cadeira é cobrada à parte."]],
		"azar": [
			["¿Eso es una moneda en el piso? Es mía.", "Is that a coin on the floor? It's mine.", "Isso é uma moeda no chão? É minha."],
			["Un turno menos, pibe. El tiempo es plata.", "One less turn, kid. Time is money.", "Um turno a menos, garoto. Tempo é dinheiro."],
			["No toques la mesa que se gasta.", "Don't touch the table, you'll wear it out.", "Não encosta na mesa que gasta."],
			["La luz la apago yo cuando te vayas.", "I'll turn off the light when you leave.", "A luz eu apago quando você for."],
			["Propina no dejo. Por principio.", "I don't tip. On principle.", "Gorjeta eu não dou. Por princípio."],
			["¿Pensás pagar el café o te hacés el distraído?", "Are you paying for the coffee or playing dumb?", "Vai pagar o café ou vai se fazer de distraído?"],
			["Contá bien las fichas. Las cuento yo después.", "Count the tiles well. I'll count them again later.", "Conta bem as peças. Depois eu conto de novo."],
			["Mi colchón tiene más plata que el banco.", "My mattress has more money than the bank.", "Meu colchão tem mais dinheiro que o banco."],
		],
		"jugada": [
			["Barato.", "Cheap.", "Barato."],
			["Eso no vale ni medio peso.", "That's not worth a dime.", "Isso não vale nem um tostão."],
			["Mm. Lo anoto en la libreta.", "Mm. Writing it in my little book.", "Hum. Vou anotar na caderneta."],
		],
		"grande": [
			["¡Eso cuesta caro! ¿Quién lo paga?", "That's expensive! Who's paying for it?", "Isso sai caro! Quem paga?"],
			["Me dolió en el bolsillo.", "That hurt my wallet.", "Doeu no bolso."],
		],
		"de_una": [["¡De una! ¡Ni siquiera me dio tiempo a cobrarte!", "In one go! I didn't even have time to charge you!", "De uma vez! Nem deu tempo de te cobrar!"]],
		"habilidad": [
			["Te cobré un turno. Cuestión de negocios.", "I charged you a turn. Just business.", "Te cobrei um turno. Questão de negócios."],
			["Turnos no regalo.", "I don't give away turns.", "Turno eu não dou de graça."],
		],
		"gana": [
			["~~¡Ladrón! ¡Devolveme cada centavo!~~ Eh... bien jugado. Gratis te lo digo.", "~~Thief! Give me back every cent!~~ Uh... well played. That compliment's free.", "~~Ladrão! Devolve cada centavo!~~ É... bem jogado. Esse elogio é de graça."],
			["Me ganaste. Pero el café lo pagás vos.", "You beat me. But you're paying for the coffee.", "Você ganhou. Mas o café é por sua conta."],
		],
		"pierde": [
			["Perdiste. Eso son diez pesos por la clase.", "You lost. That's ten bucks for the lesson.", "Perdeu. São dez pratas pela aula."],
			["Gracias por la contribución.", "Thanks for your contribution.", "Obrigado pela contribuição."],
		],
	},
	"el_tahur": {
		"intro": [["Mano corta, sonrisa larga. Empezamos.", "Short hand, long smile. Let's begin.", "Mão curta, sorriso largo. Vamos começar."]],
		"azar": [
			["¿Te falta una ficha? Qué raro. *sonríe*", "Missing a tile? How odd. *smiles*", "Faltando uma peça? Que estranho. *sorri*"],
			["En la manga tengo un as. En la otra, un doble seis.", "I've got an ace up one sleeve. A double six up the other.", "Tenho um ás numa manga. Na outra, um seis duplo."],
			["La casa siempre gana. Yo soy la casa.", "The house always wins. I'm the house.", "A casa sempre ganha. Eu sou a casa."],
			["Mirá mis manos. Mirá. Bien. Ahora no mires.", "Watch my hands. Watch. Good. Now don't look.", "Olha minhas mãos. Olha. Isso. Agora não olha."],
			["Juego desde que tengo dientes.", "I've been playing since I had teeth.", "Jogo desde que tenho dentes."],
			["Cinco fichas alcanzan para un profesional.", "Five tiles are enough for a pro.", "Cinco peças bastam para um profissional."],
			["¿Querés apostar algo más? Digo, por diversión.", "Wanna bet something else? Just for fun.", "Quer apostar mais alguma coisa? Só por diversão."],
			["Tranquilo, esta mesa no está marcada. Esta.", "Relax, this table isn't rigged. This one.", "Calma, esta mesa não está marcada. Esta."],
		],
		"jugada": [
			["Amateur, pero con onda.", "Amateur, but with style.", "Amador, mas com estilo."],
			["Hmm. Te enseñaron bien.", "Hmm. Someone taught you well.", "Hmm. Te ensinaram bem."],
			["Esa la vi venir hace tres turnos.", "Saw that coming three turns ago.", "Essa eu vi chegando faz três turnos."],
		],
		"grande": [
			["¿Y eso de dónde lo sacaste? ¿De mi manga?", "Where'd you get that? My sleeve?", "E isso você tirou de onde? Da minha manga?"],
			["Uy. Eso fue de profesional.", "Ooh. That was a pro move.", "Uau. Isso foi de profissional."],
		],
		"de_una": [["Me ganaste de una. Te voy a contratar.", "Beat me in one go. I'm hiring you.", "Me ganhou de uma vez. Vou te contratar."]],
		"habilidad": [
			["Te faltan fichas. La vida es injusta.", "You're short on tiles. Life is unfair.", "Faltam peças. A vida é injusta."],
			["Menos fichas, más emoción.", "Fewer tiles, more excitement.", "Menos peças, mais emoção."],
		],
		"gana": [
			["~~¡Hiciste trampa! ¡Eso lo inventé yo!~~ Digo... qué buena suerte tenés.", "~~You cheated! I invented that trick!~~ I mean... what great luck you have.", "~~Você roubou! Esse truque fui eu que inventei!~~ Digo... que sorte a sua."],
			["Bien jugado. Revisá tus bolsillos antes de irte.", "Well played. Check your pockets before you leave.", "Bem jogado. Confere os bolsos antes de sair."],
		],
		"pierde": [
			["La casa gana. Siempre.", "The house wins. Always.", "A casa ganha. Sempre."],
			["Volvé cuando tengas más fichas. Y más plata.", "Come back when you have more tiles. And more cash.", "Volta quando tiver mais peças. E mais grana."],
		],
	},
	"la_sombra": {
		"intro": [["*una voz sale de la oscuridad* ...jugá.", "*a voice comes from the darkness* ...play.", "*uma voz sai da escuridão* ...joga."]],
		"azar": [
			["Estoy detrás tuyo. Y adelante. Y arriba.", "I'm behind you. And in front. And above.", "Estou atrás de você. E na frente. E em cima."],
			["La lámpara parpadea cuando estoy cerca.", "The lamp flickers when I'm near.", "A lâmpada pisca quando estou perto."],
			["Shhh... las fichas también escuchan.", "Shhh... the tiles are listening too.", "Shhh... as peças também escutam."],
			["Tu Mult tiembla. Lo siento.", "Your Mult is trembling. I can feel it.", "Seu Mult está tremendo. Eu sinto."],
			["Nunca nadie me vio la cara.", "No one has ever seen my face.", "Ninguém nunca viu meu rosto."],
			["Cuando se apaga la luz... gano yo.", "When the light goes out... I win.", "Quando a luz apaga... eu ganho."],
			["*se escucha una risita en la oscuridad*", "*a giggle in the dark*", "*uma risadinha no escuro*"],
			["La mitad de todo es mía.", "Half of everything is mine.", "Metade de tudo é meu."],
		],
		"jugada": [
			["...interesante.", "...interesting.", "...interessante."],
			["*la sombra se estira*", "*the shadow stretches*", "*a sombra se estica*"],
			["Lo vi. Siempre veo.", "I saw it. I always see.", "Eu vi. Sempre vejo."],
		],
		"grande": [
			["¡Ah! ¡Mucha luz!", "Ah! Too much light!", "Ah! Luz demais!"],
			["Eso... me encandiló.", "That... blinded me.", "Isso... me ofuscou."],
		],
		"de_una": [["La luz... me desarma...", "The light... it undoes me...", "A luz... me desfaz..."]],
		"habilidad": [
			["Tu Mult, a la mitad. Como todo lo que toco.", "Your Mult, halved. Like everything I touch.", "Seu Mult, pela metade. Como tudo que eu toco."],
			["La oscuridad se come la mitad.", "The darkness eats half.", "A escuridão come metade."],
		],
		"gana": [
			["Bien... volveré cuando apagues la luz.", "Fine... I'll be back when you turn off the light.", "Tudo bem... volto quando você apagar a luz."],
			["~~Te voy a perseguir en tus sueños para siempre~~ ...buenas noches.", "~~I'll haunt your dreams forever~~ ...good night.", "~~Vou te assombrar nos seus sonhos pra sempre~~ ...boa noite."],
		],
		"pierde": [
			["Ahora sos parte de la oscuridad.", "Now you're part of the darkness.", "Agora você faz parte da escuridão."],
			["*la lámpara se apaga*", "*the lamp goes out*", "*a lâmpada apaga*"],
		],
	},
	"el_cobrador": {
		"intro": [["Buenas. Vengo por la cuota.", "Evening. I'm here to collect.", "Boa noite. Vim cobrar a parcela."]],
		"azar": [
			["Cada ficha que tirás, un peso para mí.", "Every tile you play, a buck for me.", "Cada peça que você joga, uma moeda pra mim."],
			["Tengo tu nombre en la libretita.", "I've got your name in my little notebook.", "Tenho seu nome na cadernetinha."],
			["Intereses, recargos, punitorios... me encantan.", "Interest, surcharges, late fees... I love them.", "Juros, multas, mora... eu adoro."],
			["No es personal. Bueno, un poco sí.", "It's not personal. Well, a little.", "Não é pessoal. Bom, um pouco é."],
			["¿Me firmás acá? Y acá. Y acá.", "Sign here? And here. And here.", "Assina aqui? E aqui. E aqui."],
			["El que juega, paga.", "Whoever plays, pays.", "Quem joga, paga."],
			["Tranquilo, acepto cuotas. Con interés.", "Relax, I take installments. With interest.", "Calma, aceito parcelado. Com juros."],
			["Sigo esperando. Y el reloj sigue corriendo.", "Still waiting. And the meter's still running.", "Continuo esperando. E o taxímetro correndo."],
		],
		"jugada": [
			["Anotado.", "Noted.", "Anotado."],
			["Eso suma a la cuenta.", "That goes on your tab.", "Isso vai pra conta."],
			["Mm, ficha jugada, ficha cobrada.", "Mm, tile played, tile charged.", "Hum, peça jogada, peça cobrada."],
		],
		"grande": [
			["¡Con eso me pagás tres meses!", "That covers three months!", "Com isso você paga três meses!"],
			["Uy, se te está achicando la deuda.", "Ooh, your debt is shrinking.", "Opa, sua dívida está diminuindo."],
		],
		"de_una": [["¿Pago total en una sola cuota? No lo puedo creer.", "Paid in full in one installment? Unbelievable.", "Pagamento total numa parcela só? Não acredito."]],
		"habilidad": [
			["Ficha jugada, peso cobrado.", "Tile played, dollar charged.", "Peça jogada, moeda cobrada."],
			["Cobrado. Gracias por su pago.", "Collected. Thank you for your payment.", "Cobrado. Obrigado pelo pagamento."],
		],
		"gana": [
			["Cuenta saldada. Por ahora.", "Account settled. For now.", "Conta quitada. Por enquanto."],
			["~~¡Te voy a embargar hasta el perro!~~ Digo... que tenga un buen día.", "~~I'll repossess even your dog!~~ I mean... have a nice day.", "~~Vou penhorar até o seu cachorro!~~ Digo... tenha um bom dia."],
		],
		"pierde": [
			["Se te venció el plazo.", "Your deadline has expired.", "Seu prazo venceu."],
			["Pasá por caja.", "Please proceed to the cashier.", "Passa no caixa."],
		],
	},
	"el_rencoroso": {
		"intro": [["Vos. Me acuerdo de vos.", "You. I remember you.", "Você. Eu lembro de você."]],
		"azar": [
			["En el 74 me ganaron con una Escalera. Nunca lo olvidé.", "In '74 someone beat me with an Escalera. Never forgot it.", "Em 74 me ganharam com uma Escalera. Nunca esqueci."],
			["Tengo una lista. Estás en la lista.", "I have a list. You're on the list.", "Tenho uma lista. Você está na lista."],
			["No repitas jugadas. Me ofende.", "Don't repeat plays. It offends me.", "Não repita jogadas. Me ofende."],
			["Perdonar es de débiles.", "Forgiving is for the weak.", "Perdoar é para os fracos."],
			["Mi abuelo le guardaba rencor al abuelo de tu abuelo.", "My grandpa held a grudge against your grandpa's grandpa.", "Meu avô guardava rancor do avô do seu avô."],
			["*te mira de reojo*", "*glares at you sideways*", "*te olha de canto de olho*"],
			["Me acuerdo de todas tus jugadas. Todas.", "I remember all your plays. All of them.", "Lembro de todas as suas jogadas. Todas."],
			["Ni olvido ni perdono. Ni presto fichas.", "I don't forget, don't forgive. Don't lend tiles.", "Não esqueço, não perdoo. Nem empresto peça."],
		],
		"jugada": [
			["Anotado en la lista negra.", "Added to the blacklist.", "Anotado na lista negra."],
			["Esa no la vas a poder repetir.", "You won't get to repeat that one.", "Essa você não vai poder repetir."],
			["Hmpf.", "Hmph.", "Hunf."],
		],
		"grande": [
			["Esto no te lo voy a perdonar nunca.", "I will never forgive you for this.", "Isso eu nunca vou te perdoar."],
			["¡Grrr! ¡A la lista, con letra grande!", "Grrr! On the list, in big letters!", "Grrr! Pra lista, com letra grande!"],
		],
		"de_una": [["¿De una? Esto va a durar generaciones.", "In one go? This grudge will last generations.", "De uma vez? Esse rancor vai durar gerações."]],
		"habilidad": [
			["Esa jugada ya la hiciste. No se repite.", "You already made that play. No repeats.", "Essa jogada você já fez. Não se repete."],
			["Repetir es de cobardes.", "Repeating is for cowards.", "Repetir é coisa de covarde."],
		],
		"gana": [
			["~~Te voy a odiar hasta el último de mis días, maldito~~ Muy bien jugado, de verdad.", "~~I'll hate you until my dying day, you rat~~ Very well played, really.", "~~Vou te odiar até o último dos meus dias, maldito~~ Muito bem jogado, de verdade."],
			["Me acordaré de esto. Para siempre.", "I'll remember this. Forever.", "Vou lembrar disso. Pra sempre."],
		],
		"pierde": [
			["Ahora estamos a mano. Por esta vez.", "Now we're even. This time.", "Agora estamos quites. Desta vez."],
			["Te taché de la lista. Con gusto.", "Crossed you off the list. With pleasure.", "Te risquei da lista. Com prazer."],
		],
	},
}

const FRASES_2 := {
	"el_cura": {
		"intro": [["Que el Señor bendiga esta mesa. Y a mí, sobre todo.", "May the Lord bless this table. And me, above all.", "Que o Senhor abençoe esta mesa. E a mim, principalmente."]],
		"azar": [
			["Las fichas doradas son vanidad, hijo.", "Gold tiles are vanity, my child.", "Peças douradas são vaidade, filho."],
			["Jugar no es pecado. Ganarle a un cura, sí.", "Playing isn't a sin. Beating a priest is.", "Jogar não é pecado. Ganhar de um padre, é."],
			["Dominus... domino... ¿ves? Está en la Biblia.", "Dominus... domino... see? It's in the Bible.", "Dominus... dominó... viu? Está na Bíblia."],
			["Después de esto, tres avemarías.", "After this, three Hail Marys.", "Depois disso, três ave-marias."],
			["La limosna también se juega, ¿eh?", "The collection plate is in play too, you know.", "A esmola também entra no jogo, viu?"],
			["Confesate: ¿esa ficha la robaste del pozo?", "Confess: did you steal that tile from the pile?", "Confessa: essa peça você roubou do monte?"],
			["Los últimos serán los primeros. Vos, por ejemplo.", "The last shall be first. You, for instance.", "Os últimos serão os primeiros. Você, por exemplo."],
			["Paciencia, hijo. Es una virtud.", "Patience, my child. It's a virtue.", "Paciência, filho. É uma virtude."],
		],
		"jugada": [
			["Amén.", "Amen.", "Amém."],
			["Humilde. Me gusta.", "Humble. I like it.", "Humilde. Gosto disso."],
			["Bendita sea esa ficha.", "Blessed be that tile.", "Bendita seja essa peça."],
		],
		"grande": [
			["¡Santo cielo!", "Good heavens!", "Santo Deus!"],
			["¡Milagro! ¡Milagro!", "A miracle! A miracle!", "Milagre! Milagre!"],
		],
		"de_una": [["En una sola jugada. Como la multiplicación de los panes.", "In a single play. Like the loaves and fishes.", "Numa jogada só. Como a multiplicação dos pães."]],
		"habilidad": [
			["Sin adornos, hijo. Esa mejora no cuenta.", "No frills, my child. That enhancement doesn't count.", "Sem enfeites, filho. Essa melhoria não conta."],
			["Te quité el brillo. Por tu bien.", "I removed the shine. For your own good.", "Tirei o brilho. Para o seu bem."],
		],
		"gana": [
			["~~¡Hereje! ¡Al infierno con vos y tus fichas!~~ Ehm... ve en paz, hijo.", "~~Heretic! To hell with you and your tiles!~~ Ahem... go in peace, my child.", "~~Herege! Pro inferno você e suas peças!~~ Hã... vá em paz, filho."],
			["Perdono tu victoria. Pero no la olvido.", "I forgive your victory. But I don't forget it.", "Perdoo sua vitória. Mas não esqueço."],
		],
		"pierde": [
			["Rezá un poco y volvé.", "Pray a little and come back.", "Reza um pouco e volta."],
			["Dios aprieta pero no ahorca. Yo sí.", "God squeezes but doesn't strangle. I do.", "Deus aperta mas não enforca. Eu sim."],
		],
	},
	"la_bruja": {
		"intro": [["Je, je. Tus fichas impares ya son mías.", "Heh heh. Your odd tiles are already mine.", "Hehe. Suas peças ímpares já são minhas."]],
		"azar": [
			["Ojo de sapo, pata de gallo... ¿Tenés un tres?", "Eye of toad, chicken foot... got a three?", "Olho de sapo, pé de galinha... tem um três?"],
			["Mi gato dice que vas a perder.", "My cat says you're going to lose.", "Meu gato diz que você vai perder."],
			["Los números impares huelen a azufre.", "Odd numbers smell like sulfur.", "Números ímpares cheiram a enxofre."],
			["Hoy hay luna llena. Mala señal para vos.", "Full moon tonight. Bad sign for you.", "Hoje é lua cheia. Mau sinal pra você."],
			["*revuelve algo en un caldero invisible*", "*stirs an invisible cauldron*", "*mexe um caldeirão invisível*"],
			["Abracadabra... no, ese es el mago.", "Abracadabra... no, that's the magician.", "Abracadabra... não, esse é o mágico."],
			["Te puedo convertir en sapo. Pero me da fiaca.", "I could turn you into a toad. But I can't be bothered.", "Posso te transformar em sapo. Mas dá preguiça."],
			["Je, je, je.", "Heh, heh, heh.", "He, he, he."],
		],
		"jugada": [
			["Je. Par. Qué aburrido.", "Heh. Even. How boring.", "He. Par. Que chato."],
			["Mmm, siento magia barata.", "Mmm, I sense cheap magic.", "Hum, sinto magia barata."],
			["Mi escoba juega mejor.", "My broom plays better.", "Minha vassoura joga melhor."],
		],
		"grande": [
			["¡¿Qué hechizo usaste?!", "What spell did you use?!", "Que feitiço você usou?!"],
			["¡Se me erizó la verruga!", "My wart is tingling!", "Minha verruga arrepiou!"],
		],
		"de_una": [["¡De un solo conjuro! Quiero tu receta.", "In a single spell! I want your recipe.", "Num feitiço só! Quero sua receita."]],
		"habilidad": [
			["¡Impar! ¡Al caldero!", "Odd! Into the cauldron!", "Ímpar! Pro caldeirão!"],
			["Esa ficha está embrujada. No cuenta.", "That tile is cursed. It doesn't count.", "Essa peça está enfeitiçada. Não conta."],
		],
		"gana": [
			["~~¡Te maldigo a vos, a tus fichas y a tu gato!~~ Eh... que te vaya lindo, tesoro.", "~~I curse you, your tiles and your cat!~~ Uh... have a lovely day, sweetie.", "~~Eu amaldiçoo você, suas peças e seu gato!~~ É... que você se dê bem, querido."],
			["Volveré. Las brujas siempre vuelven.", "I'll be back. Witches always come back.", "Eu volto. Bruxas sempre voltam."],
		],
		"pierde": [
			["Croac. Ups, ya te estás convirtiendo.", "Ribbit. Oops, you're already turning.", "Croac. Opa, já está virando sapo."],
			["El caldero no perdona.", "The cauldron doesn't forgive.", "O caldeirão não perdoa."],
		],
	},
	"el_borracho": {
		"intro": [["¡Hip! Sentate, amigo... ¿o son dos amigos?", "Hic! Sit down, friend... or are there two of you?", "Hic! Senta, amigo... ou são dois amigos?"]],
		"azar": [
			["¿Quién movió la mesa? ¡Hip!", "Who moved the table? Hic!", "Quem mexeu a mesa? Hic!"],
			["Veo el doble de fichas. ¡Doble de diversión!", "I see twice the tiles. Twice the fun!", "Vejo o dobro de peças. O dobro de diversão!"],
			["Mozo, otra vuelta. Para mí. Y para mí.", "Waiter, another round. For me. And me.", "Garçom, mais uma rodada. Pra mim. E pra mim."],
			["Te quiero mucho, ¿sabés? ¡Hip!", "I love you, you know that? Hic!", "Eu te amo, sabia? Hic!"],
			["Esta ficha tiene siete puntos... no, tres... ¡hip!", "This tile has seven pips... no, three... hic!", "Essa peça tem sete pontos... não, três... hic!"],
			["*canta un tango desafinado*", "*sings an out-of-tune tango*", "*canta um tango desafinado*"],
			["Yo estoy bien. La que se mueve es la lámpara.", "I'm fine. It's the lamp that's moving.", "Eu tô bem. Quem tá mexendo é a lâmpada."],
			["Contame un chiste. No, contame dos. ¡Hip!", "Tell me a joke. No, two. Hic!", "Me conta uma piada. Não, duas. Hic!"],
		],
		"jugada": [
			["¡Bravo! ¿Qué hiciste? No vi nada.", "Bravo! What did you do? Didn't see a thing.", "Bravo! O que você fez? Não vi nada."],
			["¡Hip! Linda... linda jugada.", "Hic! Nice... nice play.", "Hic! Bela... bela jogada."],
			["Brindo por eso.", "I'll drink to that.", "Um brinde a isso."],
		],
		"grande": [
			["¡Uuuh! ¡Se me pasó el pedo!", "Whoa! That sobered me right up!", "Uuuh! Passou até o porre!"],
			["¡Esto hay que festejarlo! ¡Mozo!", "We have to celebrate this! Waiter!", "Isso tem que comemorar! Garçom!"],
		],
		"de_una": [["¿Ya terminó? Si recién me sirvieron.", "It's over already? They just poured my drink.", "Já acabou? Acabaram de me servir."]],
		"habilidad": [
			["¡Hip! Tu ficha más grande se me cayó al pozo.", "Hic! Your biggest tile fell into the pile.", "Hic! Sua maior peça caiu no monte."],
			["Ups. Esa me la llevo. ¡Hip!", "Oops. I'm taking that one. Hic!", "Opa. Essa eu levo. Hic!"],
		],
		"gana": [
			["~~¡¿Me ganaste?! ¡Hip! ¡Te voy a... a... a...!~~ Zzz...", "~~You beat me?! Hic! I'm gonna... gonna... gonna...!~~ Zzz...", "~~Você me ganhou?! Hic! Vou te... te... te...!~~ Zzz..."],
			["¡Ganaste! ¡La próxima ronda la pagás vos!", "You won! Next round's on you!", "Você ganhou! A próxima rodada é sua!"],
		],
		"pierde": [
			["¡Gané! Creo. ¿Gané? ¡Hip!", "I won! I think. Did I win? Hic!", "Ganhei! Acho. Ganhei? Hic!"],
			["No te pongas triste. Tomá algo.", "Don't be sad. Have a drink.", "Não fica triste. Toma alguma coisa."],
		],
	},
	"el_comisario": {
		"intro": [["Documentos, por favor. Y sin descartar.", "Papers, please. And no discarding.", "Documentos, por favor. E nada de descartar."]],
		"azar": [
			["Acá descartar es delito.", "Discarding is a crime here.", "Aqui descartar é crime."],
			["Tengo el ojo puesto en esas manos.", "I've got my eye on those hands.", "Estou de olho nessas mãos."],
			["Circulen. Bueno, vos no. Vos jugá.", "Move along. Well, not you. You play.", "Circulando. Bom, você não. Você joga."],
			["¿Ese doble tiene permiso?", "Does that double have a permit?", "Essa dupla tem licença?"],
			["Este bar está bajo vigilancia.", "This bar is under surveillance.", "Este bar está sob vigilância."],
			["Todo lo que diga puede ser usado en su contra.", "Anything you say can be used against you.", "Tudo que disser pode ser usado contra você."],
			["*hace sonar el silbato*", "*blows his whistle*", "*apita o apito*"],
			["Tranquilo. Si no hiciste nada, no tenés nada que temer.", "Relax. If you did nothing, you've nothing to fear.", "Calma. Se não fez nada, não tem o que temer."],
		],
		"jugada": [
			["Jugada registrada.", "Play recorded.", "Jogada registrada."],
			["Todo en regla.", "All in order.", "Tudo nos conformes."],
			["Mm. Sospechoso.", "Mm. Suspicious.", "Hum. Suspeito."],
		],
		"grande": [
			["¡Alto ahí! ¿Eso es legal?", "Hold it! Is that legal?", "Parado aí! Isso é legal?"],
			["Esto amerita un informe.", "This calls for a report.", "Isso merece um relatório."],
		],
		"de_una": [["¡Robo a mano armada! En una sola jugada.", "Armed robbery! In a single play.", "Assalto à mão armada! Numa jogada só."]],
		"habilidad": [
			["Prohibido descartar. Está en el reglamento.", "No discarding. It's in the rulebook.", "Proibido descartar. Está no regulamento."],
			["Ni se te ocurra tirar fichas.", "Don't even think about dumping tiles.", "Nem pense em jogar peças fora."],
		],
		"gana": [
			["Quedás libre. Por falta de pruebas.", "You're free to go. Lack of evidence.", "Está liberado. Por falta de provas."],
			["~~¡Queda detenido por exceso de suerte!~~ Ehm, circule, circule.", "~~You're under arrest for excessive luck!~~ Ahem, move along, move along.", "~~Está preso por excesso de sorte!~~ Hã, circulando, circulando."],
		],
		"pierde": [
			["Caso cerrado.", "Case closed.", "Caso encerrado."],
			["Pasás la noche en el calabozo. Con las fichas.", "You'll spend the night in the cell. With the tiles.", "Vai passar a noite na cela. Com as peças."],
		],
	},
	"la_duquesa": {
		"intro": [["Encantada. No me toques el guante.", "Charmed. Don't touch my glove.", "Encantada. Não toque na minha luva."]],
		"azar": [
			["En mi palacio el dominó es de marfil y oro.", "In my palace, dominoes are ivory and gold.", "No meu palácio o dominó é de marfim e ouro."],
			["Una ficha sola es de pobres, querido.", "Playing one tile is so common, darling.", "Uma peça só é coisa de pobre, querido."],
			["¿Este bar no tiene alfombra roja?", "Does this bar not have a red carpet?", "Este bar não tem tapete vermelho?"],
			["Mi abuelo era duque. Mi perro también.", "My grandfather was a duke. So was my dog.", "Meu avô era duque. Meu cachorro também."],
			["Qué olor a pueblo.", "It smells so... common here.", "Que cheiro de plebe."],
			["*se abanica con desdén*", "*fans herself disdainfully*", "*se abana com desdém*"],
			["Apurate, que a las doce me convierto en calabaza.", "Hurry, at midnight I turn into a pumpkin.", "Anda logo, à meia-noite eu viro abóbora."],
			["Dos fichas como mínimo. Hay que tener clase.", "Two tiles minimum. One must have class.", "Duas peças no mínimo. É preciso ter classe."],
		],
		"jugada": [
			["Correcto. Casi elegante.", "Proper. Almost elegant.", "Correto. Quase elegante."],
			["Mm, aceptable para un plebeyo.", "Mm, acceptable for a commoner.", "Hum, aceitável para um plebeu."],
			["Ay, qué tierno.", "Oh, how quaint.", "Ai, que fofo."],
		],
		"grande": [
			["¡Oh! ¡Me desmayo!", "Oh! I'm going to faint!", "Oh! Vou desmaiar!"],
			["¡Que alguien me traiga las sales!", "Someone fetch my smelling salts!", "Alguém me traga os sais!"],
		],
		"de_una": [["¡En una sola jugada! Qué falta de modales.", "In a single play! How terribly rude.", "Numa jogada só! Que falta de modos."]],
		"habilidad": [
			["¿Una sola ficha? Qué vulgar. Dos, mínimo.", "Just one tile? How vulgar. Two at least.", "Uma peça só? Que vulgar. Duas, no mínimo."],
			["Acá se juega con etiqueta, querido.", "We play with etiquette here, darling.", "Aqui se joga com etiqueta, querido."],
		],
		"gana": [
			["~~¡Plebeyo inmundo! ¡Que te corten la...!~~ Ejem. Qué velada encantadora.", "~~Filthy peasant! Off with your...!~~ Ahem. What a lovely evening.", "~~Plebeu imundo! Cortem-lhe a...!~~ Hum. Que noite encantadora."],
			["Ganaste. Te invito al palacio. A la cocina.", "You won. You're invited to the palace. The kitchen.", "Você ganhou. Está convidado ao palácio. À cozinha."],
		],
		"pierde": [
			["Era de esperar, querido.", "As expected, darling.", "Era de se esperar, querido."],
			["La nobleza obliga. A ganar.", "Noblesse oblige. To win.", "A nobreza obriga. A ganhar."],
		],
	},
	"el_mozo": {
		"intro": [["¿Qué le sirvo? ¿Una derrota con hielo?", "What can I get you? A defeat on the rocks?", "O que vai ser? Uma derrota com gelo?"]],
		"azar": [
			["¿Algo más? ¿Un cortado? ¿Una medialuna?", "Anything else? A coffee? A croissant?", "Mais alguma coisa? Um café? Um croissant?"],
			["La mitad de los puntos es la propina, ¿no?", "Half the points is the tip, right?", "Metade dos pontos é a gorjeta, né?"],
			["Ya vengo. *no viene*", "Be right back. *doesn't come back*", "Já volto. *não volta*"],
			["La mesa siete está hace una hora esperando.", "Table seven has been waiting for an hour.", "A mesa sete está esperando faz uma hora."],
			["*limpia la mesa con un trapo sucio*", "*wipes the table with a dirty rag*", "*limpa a mesa com um pano sujo*"],
			["Las fichas se sirven a temperatura ambiente.", "Tiles are served at room temperature.", "As peças são servidas em temperatura ambiente."],
			["Hoy la especialidad es doble seis con papas.", "Today's special is double six with fries.", "O especial de hoje é seis duplo com fritas."],
			["Cuidado que la mesa está recién limpia. Mentira.", "Careful, the table was just cleaned. Not really.", "Cuidado que a mesa acabou de ser limpa. Mentira."],
		],
		"jugada": [
			["Marchando.", "Coming right up.", "Saindo."],
			["Muy rico, ¿algo más?", "Very nice, anything else?", "Muito bom, mais alguma coisa?"],
			["Le traigo la cuenta de eso.", "I'll bring the check for that.", "Vou trazer a conta disso."],
		],
		"grande": [
			["¡Eso es un banquete!", "That's a feast!", "Isso é um banquete!"],
			["¡Se me cae la bandeja!", "I'm dropping my tray!", "Vou derrubar a bandeja!"],
		],
		"de_una": [["¿Ya? ¡Si ni le traje la carta!", "Already? I didn't even bring you the menu!", "Já? Eu nem trouxe o cardápio!"]],
		"habilidad": [
			["Media porción, nomás.", "Half portion, that's all.", "Meia porção, só isso."],
			["La casa se queda con la mitad.", "The house keeps half.", "A casa fica com a metade."],
		],
		"gana": [
			["¡La cuenta, por favor! Ah no, ese soy yo.", "Check, please! Oh wait, that's me.", "A conta, por favor! Ah não, esse sou eu."],
			["~~¡Ojalá te caiga mal la comida!~~ ¡Gracias, vuelva pronto!", "~~I hope the food disagrees with you!~~ Thank you, come again!", "~~Tomara que a comida te faça mal!~~ Obrigado, volte sempre!"],
		],
		"pierde": [
			["Mesa liberada. ¡El que sigue!", "Table's free. Next!", "Mesa liberada. O próximo!"],
			["Le dejo la cuenta. Y la derrota.", "Here's your check. And your defeat.", "Aqui está a conta. E a derrota."],
		],
	},
	"el_patron": {
		"intro": [["Este bar es mío. Esta mesa es mía. Vos... ya veremos.", "This bar is mine. This table is mine. You... we'll see.", "Este bar é meu. Esta mesa é minha. Você... veremos."]],
		"azar": [
			["Acá el objetivo lo pongo yo.", "Around here, I set the target.", "Aqui quem define o objetivo sou eu."],
			["¿Sabés cuántos se sentaron en esa silla? Pocos se levantaron.", "Know how many sat in that chair? Few got up.", "Sabe quantos sentaram nessa cadeira? Poucos levantaram."],
			["*le da una pitada larga al habano*", "*takes a long puff of his cigar*", "*dá uma tragada longa no charuto*"],
			["El humo es mío también.", "The smoke is mine too.", "A fumaça também é minha."],
			["En este barrio no se mueve una ficha sin que yo sepa.", "Not a tile moves in this neighborhood without me knowing.", "Neste bairro não se mexe uma peça sem eu saber."],
			["Tomate tu tiempo. Pero no mucho.", "Take your time. But not too much.", "Leve seu tempo. Mas não muito."],
			["Me gustás, pibe. Me recordás a mí. Pero más pobre.", "I like you, kid. You remind me of me. But poorer.", "Gosto de você, garoto. Me lembra eu. Mas mais pobre."],
			["Los muchachos están afuera. Por si acaso.", "The boys are outside. Just in case.", "Os rapazes estão lá fora. Só por garantia."],
		],
		"jugada": [
			["Mm. Respetable.", "Mm. Respectable.", "Hum. Respeitável."],
			["Eso no me asusta.", "That doesn't scare me.", "Isso não me assusta."],
			["Seguí, seguí.", "Go on, go on.", "Continua, continua."],
		],
		"grande": [
			["*se le cae la ceniza del habano*", "*the ash falls off his cigar*", "*a cinza cai do charuto*"],
			["Ahá. Tenés agallas.", "Aha. You've got guts.", "Ahá. Você tem coragem."],
		],
		"de_una": [["En una. Nadie me hizo eso en treinta años.", "In one. Nobody's done that to me in thirty years.", "De uma. Ninguém fez isso comigo em trinta anos."]],
		"habilidad": [
			["En mi mesa el objetivo es más alto. Es la casa.", "At my table the target's higher. House rules.", "Na minha mesa o objetivo é mais alto. Regra da casa."],
			["Te subí la vara. Por respeto.", "I raised the bar. Out of respect.", "Subi a régua. Por respeito."],
		],
		"gana": [
			["~~Muchachos, entren~~ Muchachos... aplaudan al señor.", "~~Boys, come in~~ Boys... give the gentleman a hand.", "~~Rapazes, entrem~~ Rapazes... aplaudam o senhor."],
			["Ganaste. Desde hoy tenés mesa propia en mi bar.", "You won. From today you have your own table in my bar.", "Você ganhou. A partir de hoje tem mesa própria no meu bar."],
		],
		"pierde": [
			["Fue un placer. Para mí.", "It was a pleasure. For me.", "Foi um prazer. Pra mim."],
			["La casa gana. Y la casa soy yo.", "The house wins. And I'm the house.", "A casa ganha. E a casa sou eu."],
		],
	},
	"el_gringo": {
		"intro": [["Hello, amigou. Yo aprender el dominó ayer.", "Hola, friend. I learn the domino yesterday.", "Hello, amigou. Eu aprender o dominó ontem."]],
		"azar": [
			["¿Dónde está el bathroom? ¿El baño? Okey.", "Where is el baño? The bathroom? Okay.", "Onde está o bathroom? O banheiro? Okey."],
			["El número uno is my favorite. Pero no puntúa.", "Number one is my favorito. But it doesn't score.", "O número um is my favorite. Mas não pontua."],
			["Very bueno el mate. Muy hot.", "Very bueno the mate. Muy hot.", "Very bom o chimarrão. Muito hot."],
			["En mi país jugamos con dados. Más fácil.", "In my country we play with dice. Easier.", "No meu país jogamos com dados. Mais fácil."],
			["¿Cómo se dice 'I'm winning'? Ah, sí: 'estoy ganando'.", "How do you say 'estoy ganando'? Oh yes: 'I'm winning'.", "Como se diz 'I'm winning'? Ah, sim: 'tô ganhando'."],
			["Yo amo el tango. Y el asado. Y ganarte.", "I love tango. And barbecue. And beating you.", "Eu amo o tango. E o churrasco. E te ganhar."],
			["¿Esto es 'capicúa'? Qué palabra tan funny.", "Is this 'capicúa'? What a funny word.", "Isso é 'capicúa'? Que palavra tão funny."],
			["Yo tener cambio en dólares, si querés.", "I have change in dollars, if you want.", "Eu ter troco em dólar, se quiser."],
		],
		"jugada": [
			["Nice. ¿Se dice 'naiz'?", "Nice. Or how you say... 'bien'?", "Nice. Se diz 'naiz'?"],
			["Okey, okey.", "Okay, okay.", "Okey, okey."],
			["Wow. Muy... how do you say... jugada.", "Wow. Very... how you say... play.", "Wow. Muito... how do you say... jogada."],
		],
		"grande": [
			["Oh my God! ¡Oh mi Dios!", "Oh my God! ¡Dios mío!", "Oh my God! Meu Deus!"],
			["¡Holy guacamole!", "Holy guacamole!", "Holy guacamole!"],
		],
		"de_una": [["¿One shot? ¿De una? Incredible.", "One shot? ¿De una? Incredible.", "One shot? De uma vez? Incrível."]],
		"habilidad": [
			["The ones no cuentan. Sorry, amigou.", "The ones don't count. Sorry, amigo.", "The ones não contam. Sorry, amigou."],
			["Uno es nada. One is nothing.", "One is nothing. Uno es nada.", "Um é nada. One is nothing."],
		],
		"gana": [
			["~~What the f... you cheating little...~~ Oh, ¡felicitaciones, amigou!", "~~What the f... you cheating little...~~ Oh, congratulations, amigo!", "~~What the f... seu trapaceiro...~~ Oh, parabéns, amigou!"],
			["You win! Yo volver a mi país a llorar.", "You win! I go back to my country to cry.", "You win! Eu voltar pro meu país chorar."],
		],
		"pierde": [
			["Game over, amigou.", "Game over, amigo.", "Game over, amigou."],
			["¡Yo ganar! Esto es muy 'bárbaro'.", "I win! This is very 'bárbaro'.", "Eu ganhar! Isso é muito 'bárbaro'."],
		],
	},
	"la_monja": {
		"intro": [["Paz y bien. Y nada de blancas.", "Peace and goodwill. And no blanks.", "Paz e bem. E nada de brancas."]],
		"azar": [
			["El silencio es oro. Y vos hacés mucho ruido.", "Silence is golden. And you're very noisy.", "O silêncio é ouro. E você faz muito barulho."],
			["Las fichas en blanco me recuerdan al hábito. No se tocan.", "Blank tiles remind me of my habit. Hands off.", "As peças em branco me lembram o hábito. Não se toca."],
			["*hace la señal de la cruz*", "*makes the sign of the cross*", "*faz o sinal da cruz*"],
			["Esa ficha... ¿la juraste antes de jugarla?", "That tile... did you swear on it first?", "Essa peça... você jurou antes de jogar?"],
			["En el convento jugamos por galletitas.", "At the convent we play for cookies.", "No convento jogamos por biscoitos."],
			["Te estoy vigilando, como la Madre Superiora.", "I'm watching you, like the Mother Superior.", "Estou te vigiando, como a Madre Superiora."],
			["Paciencia. Yo llevo cuarenta años esperando.", "Patience. I've been waiting forty years.", "Paciência. Eu espero há quarenta anos."],
			["Sin malas palabras en mi mesa.", "No bad words at my table.", "Sem palavrão na minha mesa."],
		],
		"jugada": [
			["Muy bien, hijo. Puro y sencillo.", "Very good, child. Pure and simple.", "Muito bem, filho. Puro e simples."],
			["Ave María.", "Hail Mary.", "Ave Maria."],
			["Hm. Podría ser más devota.", "Hm. Could be more devout.", "Hum. Podia ser mais devota."],
		],
		"grande": [
			["¡Jesús, María y José!", "Jesus, Mary and Joseph!", "Jesus, Maria, José!"],
			["¡Por todos los santos!", "By all the saints!", "Por todos os santos!"],
		],
		"de_una": [["¡En una sola! Esto lo tengo que confesar.", "In just one! I'll have to confess this.", "Numa só! Isso eu vou ter que confessar."]],
		"habilidad": [
			["Esa tiene un blanco. No cuenta, hijo.", "That one has a blank. Doesn't count, child.", "Essa tem um branco. Não conta, filho."],
			["Lo blanco es sagrado.", "Blank is sacred.", "O branco é sagrado."],
		],
		"gana": [
			["~~¡Que te parta un ray...!~~ Que Dios te bendiga, hijo.", "~~May lightning strike y...!~~ God bless you, child.", "~~Que um raio te par...!~~ Que Deus te abençoe, filho."],
			["Ganaste. Rezaré por mí.", "You won. I'll pray for myself.", "Você ganhou. Vou rezar por mim."],
		],
		"pierde": [
			["La soberbia se paga, hijo.", "Pride comes before a fall, child.", "A soberba se paga, filho."],
			["Te espero el domingo en misa.", "See you at Sunday mass.", "Te espero domingo na missa."],
		],
	},
}

const FRASES_3 := {
	"el_zurdo": {
		"intro": [["Acá se juega por izquierda. Como Dios manda.", "Here we play on the left. As God intended.", "Aqui se joga pela esquerda. Como manda o figurino."]],
		"azar": [
			["La derecha está sobrevalorada.", "The right side is overrated.", "A direita é superestimada."],
			["Las tijeras nunca me anduvieron. Por eso juego dominó.", "Scissors never worked for me. That's why I play dominoes.", "Tesoura nunca funcionou pra mim. Por isso jogo dominó."],
			["Mi mano izquierda vale por dos.", "My left hand is worth two.", "Minha mão esquerda vale por duas."],
			["Escribir con la izquierda mancha todo. Ganar, no.", "Writing left-handed smudges everything. Winning doesn't.", "Escrever com a esquerda borra tudo. Ganhar, não."],
			["¿Viste ese extremo derecho? Hacé de cuenta que no existe.", "See that right end? Pretend it doesn't exist.", "Viu essa ponta direita? Finge que não existe."],
			["Izquierda, izquierda, izquierda...", "Left, left, left...", "Esquerda, esquerda, esquerda..."],
			["Yo nací al revés y me fue bárbaro.", "I was born backwards and it worked out great.", "Eu nasci ao contrário e deu tudo certo."],
			["Las agujas del reloj van para el lado equivocado.", "Clock hands go the wrong way.", "Os ponteiros do relógio vão pro lado errado."],
		],
		"jugada": [
			["Por izquierda, así me gusta.", "On the left, that's how I like it.", "Pela esquerda, assim que eu gosto."],
			["Zurda prolija.", "Neat lefty work.", "Canhota caprichada."],
			["Mm. Se puede mejorar.", "Mm. Could be better.", "Hum. Dá pra melhorar."],
		],
		"grande": [
			["¡Zurdazo al ángulo!", "Left-footed screamer into the top corner!", "Chute de canhota no ângulo!"],
			["¡Eso fue de zurda y de lujo!", "That was a left-handed masterpiece!", "Essa foi de canhota e de luxo!"],
		],
		"de_una": [["¡De una, de zurda! Me emocioné.", "In one go, left-handed! I'm moved.", "De uma, de canhota! Me emocionei."]],
		"habilidad": [
			["Por derecha no, campeón.", "Not on the right, champ.", "Pela direita não, campeão."],
			["El lado derecho está cerrado por reformas.", "The right side is closed for renovations.", "O lado direito está fechado para reforma."],
		],
		"gana": [
			["~~¡Diestro tenías que ser, desgraciado!~~ Ejem. Buena zurda, la tuya.", "~~Of course you're right-handed, you wretch!~~ Ahem. Nice left hand.", "~~Tinha que ser destro, desgraçado!~~ Hum. Bela canhota, a sua."],
			["Me ganaste por derecha. Duele doble.", "You beat me fair and square. Hurts double.", "Você me ganhou direitinho. Dói em dobro."],
		],
		"pierde": [
			["La izquierda nunca falla.", "The left never fails.", "A esquerda nunca falha."],
			["Practicá con la otra mano.", "Practice with your other hand.", "Treina com a outra mão."],
		],
	},
	"el_apurado": {
		"intro": [["¡Rápido-rápido-rápido, que tengo un turno en el dentista!", "Quick-quick-quick, I've got a dentist appointment!", "Rápido-rápido-rápido, tenho dentista daqui a pouco!"]],
		"azar": [
			["¿Ya? ¿Ya? ¿Ya está? ¿No? ¿Y ahora?", "Done? Done? Done yet? No? How about now?", "Já? Já? Já foi? Não? E agora?"],
			["¡Dale-dale-dale!", "Come on-come on-come on!", "Vai-vai-vai!"],
			["Pensá más rápido, que el colectivo pasa a las nueve.", "Think faster, the bus comes at nine.", "Pensa mais rápido, o ônibus passa às nove."],
			["*mira el reloj por quinta vez*", "*checks his watch for the fifth time*", "*olha o relógio pela quinta vez*"],
			["El tiempo es oro y vos lo estás tirando.", "Time is gold and you're wasting it.", "Tempo é ouro e você está desperdiçando."],
			["Tengo tres partidas más esta noche. ¡Tres!", "I've got three more games tonight. Three!", "Tenho mais três partidas hoje. Três!"],
			["Te saqué dos turnos para que no te duermas.", "I took two turns so you won't fall asleep.", "Tirei dois turnos pra você não dormir."],
			["¿Querés que te cebe un mate mientras? ¡No, no hay tiempo!", "Want a mate while you wait? No, no time!", "Quer um chimarrão enquanto isso? Não, não dá tempo!"],
		],
		"jugada": [
			["¡Bien, rápido, siguiente!", "Good, quick, next!", "Boa, rápido, próxima!"],
			["¡Por fin!", "Finally!", "Finalmente!"],
			["¡Más rápido la próxima!", "Faster next time!", "Mais rápido na próxima!"],
		],
		"grande": [
			["¡Eso! ¡Así de rápido me gusta!", "Yes! That's the speed I like!", "Isso! Assim rápido que eu gosto!"],
			["¡Uh, qué velocidad!", "Whoa, what speed!", "Uau, que velocidade!"],
		],
		"de_una": [["¡En una! ¡Llego al dentista! ¡Gracias!", "In one! I'll make my appointment! Thanks!", "De uma! Vou chegar no dentista! Obrigado!"]],
		"habilidad": [
			["Menos turnos, más acción. ¡Vamos!", "Fewer turns, more action. Let's go!", "Menos turnos, mais ação. Vamos!"],
			["No hay tiempo para turnos extra.", "No time for extra turns.", "Não dá tempo pra turno extra."],
		],
		"gana": [
			["~~¡Me hiciste perder el colectivo, infeliz!~~ ¡Bien jugado! ¡Chau, chau, chau!", "~~You made me miss my bus, you lousy...!~~ Well played! Bye, bye, bye!", "~~Você me fez perder o ônibus, infeliz!~~ Bem jogado! Tchau, tchau, tchau!"],
			["¡Perdí pero rápido! Eso es lo importante.", "I lost, but fast! That's what matters.", "Perdi, mas rápido! Isso que importa."],
		],
		"pierde": [
			["¡Listo! ¡Me voy! ¡Chau!", "Done! I'm off! Bye!", "Pronto! Tô indo! Tchau!"],
			["Te ganó el reloj, no yo.", "The clock beat you, not me.", "Quem te ganhou foi o relógio, não eu."],
		],
	},
	"el_sordo": {
		"intro": [["¡¿QUÉ?! ¡AH, SÍ! ¡SENTATE!", "WHAT?! OH, YES! SIT DOWN!", "O QUÊ?! AH, SIM! SENTA!"]],
		"azar": [
			["¡¿CÓMO?! ¡NO TE ESCUCHO!", "WHAT?! I CAN'T HEAR YOU!", "COMO?! NÃO TE ESCUTO!"],
			["¡¿DIJISTE DOBLE?! ¡¿O POBRE?!", "DID YOU SAY DOUBLE?! OR TROUBLE?!", "VOCÊ DISSE DUPLA?! OU DÚVIDA?!"],
			["¡LA MÚSICA ESTÁ MUY BAJA!", "THE MUSIC IS TOO QUIET!", "A MÚSICA ESTÁ MUITO BAIXA!"],
			["*se acomoda el audífono* ¡PIIIIII!", "*adjusts his hearing aid* EEEEEEE!", "*ajeita o aparelho* PIIIIII!"],
			["¡HABLÁ MÁS FUERTE, PIBE!", "SPEAK UP, KID!", "FALA MAIS ALTO, GAROTO!"],
			["¡LAS FICHAS NO HACEN RUIDO! ¡ESTÁN ROTAS!", "THE TILES MAKE NO NOISE! THEY'RE BROKEN!", "AS PEÇAS NÃO FAZEM BARULHO! ESTÃO QUEBRADAS!"],
			["¡¿QUÉ HORA ES?! ¡¿CÓMO QUE 'JUGÁ'?!", "WHAT TIME IS IT?! WHAT DO YOU MEAN 'PLAY'?!", "QUE HORAS SÃO?! COMO ASSIM 'JOGA'?!"],
			["¡YO ESCUCHO PERFECTO!", "MY HEARING IS PERFECT!", "EU ESCUTO PERFEITAMENTE!"],
		],
		"jugada": [
			["¡¿QUÉ JUGASTE?!", "WHAT DID YOU PLAY?!", "O QUE VOCÊ JOGOU?!"],
			["¡AH! ¡BIEN!", "OH! GOOD!", "AH! BOA!"],
			["¡NO ESCUCHÉ EL CLACK!", "I DIDN'T HEAR THE CLACK!", "NÃO OUVI O CLAQUE!"],
		],
		"grande": [
			["¡ESO SÍ LO ESCUCHÉ!", "THAT ONE I HEARD!", "ESSA EU OUVI!"],
			["¡¿EXPLOTÓ ALGO?!", "DID SOMETHING EXPLODE?!", "EXPLODIU ALGUMA COISA?!"],
		],
		"de_una": [["¡¿YA GANASTE?! ¡NO ME AVISÓ NADIE!", "YOU ALREADY WON?! NOBODY TOLD ME!", "JÁ GANHOU?! NINGUÉM ME AVISOU!"]],
		"habilidad": [
			["¡LAS FICHAS BASE A LA MITAD! ¡¿ME ESCUCHÁS?!", "BASE CHIPS HALVED! CAN YOU HEAR ME?!", "FICHAS BASE PELA METADE! TÁ ME OUVINDO?!"],
			["¡MITAD! ¡MI-TAD!", "HALF! HA-ALF!", "METADE! ME-TA-DE!"],
		],
		"gana": [
			["~~¡¡¡TRAMPOSO DE PORQUERÍA, TE VOY A...!!!~~ ¡¿QUÉ?! ¡NO DIJE NADA!", "~~YOU ROTTEN CHEATER, I'M GONNA...!!!~~ WHAT?! I DIDN'T SAY ANYTHING!", "~~TRAPACEIRO DE UMA FIGA, EU VOU...!!!~~ O QUÊ?! EU NÃO DISSE NADA!"],
			["¡¿GANASTE?! ¡¿CÓMO?! ¡FELICIDADES!", "YOU WON?! HOW?! CONGRATULATIONS!", "VOCÊ GANHOU?! COMO?! PARABÉNS!"],
		],
		"pierde": [
			["¡PERDISTE! ¡PER-DIS-TE!", "YOU LOST! YOU. LOST!", "VOCÊ PERDEU! PER-DEU!"],
			["¡¿QUÉ DECÍS?! ¡NO TE ESCUCHO LLORAR!", "WHAT?! I CAN'T HEAR YOU CRYING!", "O QUÊ?! NÃO TE OUÇO CHORAR!"],
		],
	},
	"el_ciego": {
		"intro": [["Sentate. Te reconozco por el perfume.", "Sit down. I recognize you by your cologne.", "Senta. Te reconheço pelo perfume."]],
		"azar": [
			["Las fichas grandes me encandilan.", "Big tiles dazzle me.", "Peças grandes me ofuscam."],
			["¿De qué color es la mesa? No me digas.", "What color is the table? Don't tell me.", "De que cor é a mesa? Não me conta."],
			["Leo las fichas con los dedos. Esa tuya tiene un cinco.", "I read tiles with my fingers. Yours has a five.", "Leio as peças com os dedos. Essa sua tem um cinco."],
			["*palpa la mesa buscando el vaso*", "*feels the table looking for his glass*", "*apalpa a mesa procurando o copo*"],
			["El que no ve, escucha más. Te escucho pensar.", "Those who can't see hear more. I hear you thinking.", "Quem não vê, escuta mais. Te escuto pensando."],
			["Más de ocho puntos y no veo nada.", "More than eight pips and I see nothing.", "Mais de oito pontos e não vejo nada."],
			["¿Hay alguien ahí? Ah, sos vos.", "Anyone there? Oh, it's you.", "Tem alguém aí? Ah, é você."],
			["Tranquilo, no hago trampa. No puedo.", "Relax, I don't cheat. I can't.", "Calma, eu não trapaceio. Não consigo."],
		],
		"jugada": [
			["Sonó lindo eso.", "That sounded nice.", "Isso soou bonito."],
			["Clack. Buena ficha, por el ruido.", "Clack. Good tile, by the sound of it.", "Claque. Boa peça, pelo barulho."],
			["Mm. La sentí venir.", "Mm. I felt that coming.", "Hum. Senti chegando."],
		],
		"grande": [
			["¡Uy! ¡Eso hasta yo lo vi!", "Whoa! Even I saw that!", "Uau! Até eu vi essa!"],
			["¡Qué fogonazo!", "What a flash!", "Que clarão!"],
		],
		"de_una": [["¿Ya está? Ni me dio tiempo a palpar.", "Already? I didn't even get to feel it.", "Já era? Nem deu tempo de apalpar."]],
		"habilidad": [
			["Esa suma mucho. No la veo, no cuenta.", "That one adds up too much. I can't see it, it doesn't count.", "Essa soma demais. Não vejo, não conta."],
			["Demasiados puntos. Me encandila.", "Too many pips. It blinds me.", "Pontos demais. Me ofusca."],
		],
		"gana": [
			["No lo vi venir. Pero lo escuché clarito.", "Didn't see it coming. But I heard it loud and clear.", "Não vi chegando. Mas ouvi claramente."],
			["~~¡Si te encuentro afuera, te...!~~ Bueno, no te voy a encontrar. Bien jugado.", "~~If I find you outside, I'll...!~~ Well, I won't find you. Well played.", "~~Se eu te encontrar lá fora, eu...!~~ Bom, não vou te encontrar. Bem jogado."],
		],
		"pierde": [
			["Lo veía venir. Bueno, es un decir.", "Saw that coming. Well, figure of speech.", "Eu via isso chegando. Bom, é modo de dizer."],
			["Ni falta me hizo mirar.", "Didn't even need to look.", "Nem precisei olhar."],
		],
	},
	"la_gitana": {
		"intro": [["Dame la mano, que te leo la suerte. Je.", "Give me your hand, I'll read your fortune. Heh.", "Me dá a mão, que eu leio sua sorte. He."]],
		"azar": [
			["Veo... veo... una derrota en tu futuro.", "I see... I see... a defeat in your future.", "Vejo... vejo... uma derrota no seu futuro."],
			["Las cartas no mienten. Las fichas, a veces.", "Cards don't lie. Tiles, sometimes.", "As cartas não mentem. As peças, às vezes."],
			["Los números pares traen mala suerte. Lo dice la bola.", "Even numbers bring bad luck. The crystal ball says so.", "Números pares trazem azar. A bola de cristal diz."],
			["Tu línea de la vida es cortita, ¿eh?", "Your life line is quite short, huh?", "Sua linha da vida é curtinha, hein?"],
			["Crucen mi mano con plata y les digo el futuro.", "Cross my palm with silver and I'll tell your future.", "Cruze minha mão com prata e eu conto o futuro."],
			["*mira fijo la bola de cristal*", "*stares into her crystal ball*", "*encara a bola de cristal*"],
			["Una mujer morena te va a ganar. Soy yo.", "A dark-haired woman will beat you. It's me.", "Uma mulher morena vai te ganhar. Sou eu."],
			["Los astros están de mi lado esta noche.", "The stars are on my side tonight.", "Os astros estão do meu lado hoje."],
		],
		"jugada": [
			["Eso ya lo había visto en la bola.", "I already saw that in the ball.", "Isso eu já tinha visto na bola."],
			["Predecible.", "Predictable.", "Previsível."],
			["Mm. Las cartas dicen 'meh'.", "Mm. The cards say 'meh'.", "Hum. As cartas dizem 'meh'."],
		],
		"grande": [
			["¡Eso no estaba en las cartas!", "That wasn't in the cards!", "Isso não estava nas cartas!"],
			["¡Se me rajó la bola de cristal!", "My crystal ball just cracked!", "Minha bola de cristal rachou!"],
		],
		"de_una": [["Esto... esto no lo vi venir. Y es mi trabajo.", "I... didn't see this coming. And that's my job.", "Isso... isso eu não previ. E é meu trabalho."]],
		"habilidad": [
			["Par. Mala suerte. No cuenta.", "Even. Bad luck. Doesn't count.", "Par. Azar. Não conta."],
			["Los astros anularon esa ficha.", "The stars voided that tile.", "Os astros anularam essa peça."],
		],
		"gana": [
			["~~¡Te echo el mal de ojo por siete generaciones!~~ Eh... te veo un gran futuro, querido.", "~~I curse you with the evil eye for seven generations!~~ Uh... I see a great future for you, dear.", "~~Te rogo mau-olhado por sete gerações!~~ É... vejo um grande futuro pra você, querido."],
			["Eso no estaba escrito. Me cambio de bola.", "That wasn't written. I'm getting a new ball.", "Isso não estava escrito. Vou trocar de bola."],
		],
		"pierde": [
			["Te lo dije. Lo vi en la bola.", "Told you. Saw it in the ball.", "Eu te disse. Vi na bola."],
			["El destino no se discute.", "You can't argue with destiny.", "Destino não se discute."],
		],
	},
	"el_viejo": {
		"intro": [["En mis tiempos las fichas eran de hueso, pibe.", "In my day tiles were made of bone, kid.", "No meu tempo as peças eram de osso, garoto."]],
		"azar": [
			["En mis tiempos se jugaba con siete fichas y gracias.", "In my day we played with seven tiles and were grateful.", "No meu tempo se jogava com sete peças e agradecia."],
			["Los jóvenes de hoy no saben contar puntos.", "Young people today can't count pips.", "Os jovens de hoje não sabem contar pontos."],
			["*se queda dormido un segundo* ¿Eh? ¿Qué? Estoy despierto.", "*dozes off for a second* Eh? What? I'm awake.", "*cochila um segundo* Hã? O quê? Tô acordado."],
			["Me duele la rodilla. Va a llover.", "My knee hurts. It's going to rain.", "Meu joelho dói. Vai chover."],
			["Yo le gané a Gardel una vez. Bueno, casi.", "I beat Gardel once. Well, almost.", "Eu ganhei do Gardel uma vez. Bom, quase."],
			["Cuando yo tenía tu edad, esto era un almacén.", "When I was your age, this was a general store.", "Quando eu tinha sua idade, isso era um armazém."],
			["¿Me repetís lo que jugaste? No escuché.", "Repeat what you played? I didn't catch it.", "Repete o que você jogou? Não ouvi."],
			["Paciencia, pibe. Yo tengo poco tiempo, pero lo uso bien.", "Patience, kid. I don't have much time, but I use it well.", "Paciência, garoto. Tenho pouco tempo, mas uso bem."],
		],
		"jugada": [
			["Mm. Antes se jugaba mejor.", "Mm. People played better back then.", "Hum. Antigamente se jogava melhor."],
			["Eso me lo enseñó mi abuelo.", "My grandfather taught me that one.", "Isso quem me ensinou foi meu avô."],
			["Bien, bien. Como en el 52.", "Good, good. Like in '52.", "Bem, bem. Como em 52."],
		],
		"grande": [
			["¡Me vas a matar de un susto!", "You'll give me a heart attack!", "Você vai me matar de susto!"],
			["¡Aaay, la presión!", "Oooh, my blood pressure!", "Aaai, a pressão!"],
		],
		"de_una": [["¡En una! Ni en mis mejores años.", "In one! Not even in my best years.", "De uma! Nem nos meus melhores anos."]],
		"habilidad": [
			["Una ficha menos y un descarte menos. Como era antes.", "One less tile and one less discard. Like the old days.", "Uma peça e um descarte a menos. Como era antes."],
			["Con menos se hacía más, pibe.", "We did more with less, kid.", "Com menos se fazia mais, garoto."],
		],
		"gana": [
			["~~¡Mocoso insolente, en mis tiempos te daba con el bastón!~~ Eh... bien, bien, muchacho.", "~~Insolent brat, in my day I'd hit you with my cane!~~ Uh... good, good, young man.", "~~Moleque insolente, no meu tempo eu te dava com a bengala!~~ É... bem, bem, rapaz."],
			["Me ganaste. Ya estoy grande para esto.", "You beat me. I'm getting too old for this.", "Você me ganhou. Já estou velho pra isso."],
		],
		"pierde": [
			["La experiencia, pibe. La experiencia.", "Experience, kid. Experience.", "Experiência, garoto. Experiência."],
			["Volvé en cincuenta años.", "Come back in fifty years.", "Volta daqui a cinquenta anos."],
		],
	},
	"el_payador": {
		"intro": [["Con permiso de la mesa, voy a cantar mi tristeza.", "With the table's leave, I'll sing of how I grieve.", "Com licença da mesa, vou cantar minha tristeza."]],
		"azar": [
			["Una ficha por vuelta, y la suerte bien resuelta.", "One tile at a time, and luck works out just fine.", "Uma peça por vez, e a sorte se fez."],
			["El que piensa demasiado, se queda sentado.", "He who thinks too long just sits there all along.", "Quem pensa demais fica pra trás."],
			["Mi guitarra y mi dominó, nunca me dejan solo.", "My guitar and my dominoes never leave me alone.", "Meu violão e meu dominó nunca me deixam só."],
			["*rasguea la guitarra* Tirirín...", "*strums the guitar* Tirirín...", "*dedilha o violão* Tirirín..."],
			["Si la mano viene mala, se descarta y se regala.", "If your hand is bad, discard it and don't be sad.", "Se a mão vem ruim, descarta e pronto, enfim."],
			["En esta mesa de paño, me juego todo el año.", "At this table of green felt, I play whatever's dealt.", "Nesta mesa de feltro, jogo o ano inteiro."],
			["Pensá, pensá, compañero, que el tiempo vale dinero.", "Think, think, my friend, time is money in the end.", "Pensa, pensa, companheiro, que tempo é dinheiro."],
			["La milonga me acompaña, y la suerte no me engaña.", "The milonga's by my side, and luck's my faithful guide.", "A milonga me acompanha, e a sorte não me engana."],
		],
		"jugada": [
			["Una ficha bien jugada, merece una payada.", "A tile played with grace deserves a song in its place.", "Uma peça bem jogada merece uma toada."],
			["Linda ficha, compañero, la anoto en mi cuaderno.", "Nice tile, my friend, I'll write it down to the end.", "Bela peça, companheiro, anoto no caderno inteiro."],
			["Tirirín... tirirín...", "Tirirín... tirirín...", "Tirirín... tirirín..."],
		],
		"grande": [
			["¡Qué jugada, qué primor, se me cortó la cuerda mayor!", "What a play, what a thrill, my top string broke with the skill!", "Que jogada, que primor, arrebentou a corda maior!"],
			["¡Esto no lo canta nadie, ni el payador más grande!", "Nobody can sing this, not even the greatest bard!", "Isso ninguém canta, nem o maior cantador!"],
		],
		"de_una": [["En una sola jugada, me dejaste sin payada.", "In a single play, you took my song away.", "Numa jogada só, me deixou sem toada."]],
		"habilidad": [
			["Una por vez, compañero, que el apuro es traicionero.", "One at a time, my friend, rushing's a treacherous trend.", "Uma por vez, companheiro, que a pressa é traiçoeira."],
			["Despacito y con cuidado, que el tango es bien pausado.", "Slow and steady, take your time, tango has a measured rhyme.", "Devagarinho e com cuidado, que o tango é bem pausado."],
		],
		"gana": [
			["~~Me ganaste, desgraciado, ojalá te pise un ganado~~ ... Me ganaste, compañero, te saludo con el sombrero.", "~~You beat me, you wretch, may a cattle herd trample your neck~~ ... You beat me, my friend, I tip my hat in the end.", "~~Você me ganhou, desgraçado, que te pise um gado~~ ... Você me ganhou, companheiro, tiro o chapéu, faceiro."],
			["Hoy la suerte se me fue, mañana la buscaré.", "Today my luck has flown, tomorrow I'll find my own.", "Hoje a sorte se foi, amanhã eu busco depois."],
		],
		"pierde": [
			["Perdiste, compañero, no te pongas tan severo.", "You lost, my friend, don't take it so hard in the end.", "Você perdeu, companheiro, não fique tão sério."],
			["La payada terminó, y el que ganó fui yo.", "The song has come to an end, and the winner's me, my friend.", "A toada terminou, e quem ganhou fui eu, ora."],
		],
	},
	"la_heladera": {
		"intro": [["Brrrrr. Frizz frizz. *se abre la puerta y sale vapor frío*", "Brrrrr. Frizz frizz. *the door opens and cold mist rolls out*", "Brrrrr. Frizz frizz. *a porta abre e sai um vapor gelado*"]],
		"azar": [
			["Frizz frizz.", "Frizz frizz.", "Frizz frizz."],
			["Brrrr... ¿alguien dejó la puerta abierta?", "Brrrr... did someone leave the door open?", "Brrrr... alguém deixou a porta aberta?"],
			["*zumbido de motor* Mmmmmmmmm...", "*motor humming* Mmmmmmmmm...", "*zumbido de motor* Mmmmmmmmm..."],
			["Tengo un flan adentro. No lo toques.", "There's a flan inside me. Don't touch it.", "Tenho um pudim aqui dentro. Não mexe."],
			["Frizz... frizz... *se le prende la lucecita*", "Frizz... frizz... *her little light turns on*", "Frizz... frizz... *acende a luzinha*"],
			["Mantenete fresco. Bien fresco. Congelado, ideal.", "Stay cool. Very cool. Frozen, ideally.", "Fica fresquinho. Bem fresco. Congelado, ideal."],
			["Brrr. Me encanta el olor a cubitos.", "Brrr. I love the smell of ice cubes.", "Brrr. Adoro o cheiro de gelo."],
			["*se le cae un imán de la puerta*", "*a magnet falls off her door*", "*cai um ímã da porta*"],
		],
		"jugada": [
			["Frizz.", "Frizz.", "Frizz."],
			["Brrr. Tibia. Muy tibia esa jugada.", "Brrr. Lukewarm. Very lukewarm play.", "Brrr. Morna. Jogada bem morna."],
			["Mmmmm... *zumba*", "Mmmmm... *hums*", "Mmmmm... *zumbe*"],
		],
		"grande": [
			["¡FRIZZ FRIZZ! ¡Se me descongeló el freezer!", "FRIZZ FRIZZ! My freezer is defrosting!", "FRIZZ FRIZZ! Meu freezer descongelou!"],
			["¡Brrr! ¡Qué jugada caliente!", "Brrr! What a hot play!", "Brrr! Que jogada quente!"],
		],
		"de_una": [["¡Me cortaron la luz! ¡Me derrito! Frizz... fzzz...", "They cut my power! I'm melting! Frizz... fzzz...", "Cortaram minha luz! Tô derretendo! Frizz... fzzz..."]],
		"habilidad": [
			["Frizz frizz. Te congelé un descarte.", "Frizz frizz. I froze one of your discards.", "Frizz frizz. Congelei um descarte seu."],
			["Brrr. Ese descarte, al freezer.", "Brrr. That discard goes in the freezer.", "Brrr. Esse descarte vai pro freezer."],
		],
		"gana": [
			["~~¡Tramposo! ¡Te voy a meter en el freezer con los helados vencidos y no te saco hasta el verano, sabandija!~~ Ups. Digo... frizz frizz.", "~~Cheater! I'll lock you in the freezer with the expired ice cream and won't let you out till summer, you pest!~~ Oops. I mean... frizz frizz.", "~~Trapaceiro! Vou te trancar no freezer com os sorvetes vencidos e só te solto no verão, praga!~~ Opa. Digo... frizz frizz."],
			["Brrr... me ganaste. Me voy a enfriar un rato. Frizz.", "Brrr... you beat me. I'm going to cool off for a while. Frizz.", "Brrr... você ganhou. Vou esfriar um pouco. Frizz."],
			["*se le apaga la lucecita* ...frizz.", "*her little light goes out* ...frizz.", "*a luzinha apaga* ...frizz."],
		],
		"pierde": [
			["Frizz frizz. Quedaste congelado.", "Frizz frizz. You're frozen solid.", "Frizz frizz. Você congelou."],
			["Brrr. Te guardo en el cajón de las verduras.", "Brrr. I'll keep you in the vegetable drawer.", "Brrr. Vou te guardar na gaveta de legumes."],
		],
	},
	"el_doctor": {
		"intro": [["A ver, abra la boca y diga 'doble seis'.", "Let's see, open wide and say 'double six'.", "Vamos ver, abre a boca e diz 'seis duplo'."]],
		"azar": [
			["Le noto la ficha un poco hinchada.", "That tile looks a bit swollen to me.", "Estou achando essa peça meio inchada."],
			["Respire hondo. Otra vez. Bien, perdió igual.", "Deep breath. Again. Good, you still lost.", "Respira fundo. De novo. Bom, perdeu mesmo assim."],
			["Mi diagnóstico: le faltan dobles.", "My diagnosis: you're low on doubles.", "Meu diagnóstico: faltam duplas."],
			["*anota algo ilegible en una receta*", "*scribbles something illegible on a prescription*", "*rabisca algo ilegível numa receita*"],
			["Tome dos fichas y llámeme a la mañana.", "Take two tiles and call me in the morning.", "Tome duas peças e me ligue de manhã."],
			["Cada ficha que juegue le baja el Mult. Efectos secundarios.", "Every tile you play lowers your Mult. Side effects.", "Cada peça que jogar baixa seu Mult. Efeitos colaterais."],
			["La consulta sale cara, eh.", "This appointment is expensive, you know.", "A consulta sai cara, viu."],
			["Tiene buen pulso. Para perder.", "You have a steady hand. For losing.", "Tem boa mão. Pra perder."],
		],
		"jugada": [
			["Mm. Estable.", "Mm. Stable.", "Hum. Estável."],
			["Pronóstico reservado.", "Prognosis uncertain.", "Prognóstico reservado."],
			["Interesante caso clínico.", "Interesting clinical case.", "Caso clínico interessante."],
		],
		"grande": [
			["¡Le subió la presión al marcador!", "The scoreboard's blood pressure just spiked!", "A pressão do placar subiu!"],
			["¡Enfermera! ¡Esto es grave!", "Nurse! This is serious!", "Enfermeira! Isso é grave!"],
		],
		"de_una": [["Alta médica en una sola consulta. Increíble.", "Discharged after a single visit. Incredible.", "Alta médica numa consulta só. Incrível."]],
		"habilidad": [
			["Cada ficha, un poquito menos de Mult. Es por su salud.", "Each tile, a little less Mult. It's for your health.", "Cada peça, um pouco menos de Mult. É pela sua saúde."],
			["Reposo, mucho reposo. Y menos Mult.", "Rest, lots of rest. And less Mult.", "Repouso, muito repouso. E menos Mult."],
		],
		"gana": [
			["~~Le voy a recetar supositorios de por vida~~ Ejem. Está usted perfectamente sano. Felicitaciones.", "~~I'll prescribe you suppositories for life~~ Ahem. You're in perfect health. Congratulations.", "~~Vou te receitar supositórios pro resto da vida~~ Hum. O senhor está perfeitamente saudável. Parabéns."],
			["Me ganó. Necesito una segunda opinión.", "You beat me. I need a second opinion.", "Você me ganhou. Preciso de uma segunda opinião."],
		],
		"pierde": [
			["Lo lamento, no hubo nada que hacer.", "I'm sorry, there was nothing we could do.", "Sinto muito, não havia o que fazer."],
			["Le dejo la factura en recepción.", "I'll leave the bill at reception.", "Deixo a conta na recepção."],
		],
	},
}

const FRASES_4 := {
	"el_contrabandista": {
		"intro": [["Psst. No me viste. No estoy acá.", "Psst. You didn't see me. I'm not here.", "Psiu. Você não me viu. Eu não estou aqui."]],
		"azar": [
			["¿Querés fichas importadas? Tengo de todo.", "Want imported tiles? I've got everything.", "Quer peças importadas? Tenho de tudo."],
			["Esta mesa tiene doble fondo. Como mi valija.", "This table has a false bottom. Like my suitcase.", "Esta mesa tem fundo falso. Como minha mala."],
			["*mira a los costados* ...todo tranquilo.", "*glances around* ...all clear.", "*olha pros lados* ...tudo tranquilo."],
			["El objetivo es alto, pero la plata también.", "The target's high, but so is the payout.", "O objetivo é alto, mas a grana também."],
			["Si pregunta el comisario, yo vendo caramelos.", "If the sheriff asks, I sell candy.", "Se o delegado perguntar, eu vendo bala."],
			["Todo tiene precio. Hasta esa ficha.", "Everything has a price. Even that tile.", "Tudo tem preço. Até essa peça."],
			["Tengo un primo en el puerto. Te consigue lo que sea.", "I've got a cousin at the port. Gets you anything.", "Tenho um primo no porto. Consegue qualquer coisa."],
			["Hablá bajito.", "Keep your voice down.", "Fala baixinho."],
		],
		"jugada": [
			["Mercadería decente.", "Decent merchandise.", "Mercadoria decente."],
			["Mm. Eso en el mercado negro vale poco.", "Mm. That's worth little on the black market.", "Hum. Isso vale pouco no mercado negro."],
			["Anotado. Sin factura.", "Noted. No receipt.", "Anotado. Sem nota."],
		],
		"grande": [
			["¡Uh! Eso vale una fortuna en el puerto.", "Whoa! That's worth a fortune at the docks.", "Uau! Isso vale uma fortuna no porto."],
			["Shh, shh, no grites que nos escuchan.", "Shh, shh, don't shout, they'll hear us.", "Shh, shh, não grita que escutam a gente."],
		],
		"de_una": [["De una. Contrabando de primera, eso.", "In one go. First-class smuggling, that.", "De uma vez. Contrabando de primeira, isso."]],
		"habilidad": [
			["Objetivo más alto, ganancia más alta. Negocio.", "Higher target, higher profit. Business.", "Objetivo mais alto, lucro mais alto. Negócio."],
			["Más riesgo, más plata. Así funciona.", "More risk, more money. That's how it works.", "Mais risco, mais grana. É assim que funciona."],
		],
		"gana": [
			["Tomá tu parte. Y no me viste.", "Take your cut. And you never saw me.", "Pega sua parte. E você não me viu."],
			["~~Te voy a vender a los piratas~~ Ehm... ¡negocio cerrado, socio!", "~~I'll sell you to the pirates~~ Ahem... pleasure doing business, partner!", "~~Vou te vender pros piratas~~ Hã... negócio fechado, sócio!"],
		],
		"pierde": [
			["La mercadería se queda conmigo.", "The goods stay with me.", "A mercadoria fica comigo."],
			["Negocios son negocios.", "Business is business.", "Negócios são negócios."],
		],
	},
	"el_carterista": {
		"intro": [["Hola, hola. Lindo bolsillo tenés. Digo, linda mano.", "Hi, hi. Nice pocket you've got. I mean, nice hand.", "Oi, oi. Belo bolso você tem. Digo, bela mão."]],
		"azar": [
			["¿Ese reloj es tuyo? Era.", "Is that your watch? It was.", "Esse relógio é seu? Era."],
			["*se le caen tres billeteras del saco*", "*three wallets fall out of his coat*", "*caem três carteiras do paletó*"],
			["Yo no robo. Redistribuyo.", "I don't steal. I redistribute.", "Eu não roubo. Redistribuo."],
			["¿Dónde dejaste tu ficha más alta? Ah, ya sé dónde.", "Where'd you leave your highest tile? Oh, I know where.", "Onde você deixou sua peça mais alta? Ah, já sei onde."],
			["Manos rápidas, pibe. Manos rápidas.", "Quick hands, kid. Quick hands.", "Mãos rápidas, garoto. Mãos rápidas."],
			["Tranquilo, te dejo otra. Más chiquita.", "Relax, I'll leave you another. A smaller one.", "Calma, deixo outra. Menorzinha."],
			["Contá tus fichas. Dale, contalas.", "Count your tiles. Go on, count them.", "Conta suas peças. Vai, conta."],
			["*silba mirando el techo*", "*whistles, looking at the ceiling*", "*assobia olhando pro teto*"],
		],
		"jugada": [
			["Mm. Esa no me la llevé.", "Mm. Didn't snag that one.", "Hum. Essa eu não levei."],
			["Bien. Igual tengo la otra.", "Nice. I still have the other one.", "Boa. Mas a outra tá comigo."],
			["Ojo con esas manos. Las mías, digo.", "Watch those hands. Mine, I mean.", "Cuidado com essas mãos. As minhas, digo."],
		],
		"grande": [
			["¡Eh! ¡Eso no te lo vi en la mano!", "Hey! I didn't spot that in your hand!", "Ei! Essa eu não vi na sua mão!"],
			["¡Me la escondiste! ¡Profesional!", "You hid it from me! A pro!", "Você escondeu de mim! Profissional!"],
		],
		"de_una": [["¡De una! ¡Me robaste vos a mí!", "In one go! You robbed ME!", "De uma vez! Quem me roubou foi você!"]],
		"habilidad": [
			["*ras* Esta me la quedo.", "*swipe* I'll keep this one.", "*zás* Essa fica comigo."],
			["La más gorda, al bolsillo. Tomá, una de regalo.", "The fattest one, into my pocket. Here, have a freebie.", "A mais gorda, pro bolso. Toma, uma de brinde."],
		],
		"gana": [
			["~~¡Devolveme todo o te vacío hasta los zapatos!~~ Ehh... bien ganado. Revisá los bolsillos.", "~~Give it all back or I'll empty even your shoes!~~ Uh... well earned. Check your pockets.", "~~Devolve tudo ou te esvazio até os sapatos!~~ É... bem ganho. Confere os bolsos."],
			["Me ganaste. Tomá, te devuelvo el reloj. Bueno, un reloj.", "You beat me. Here, your watch back. Well, a watch.", "Você ganhou. Toma, devolvo seu relógio. Bom, um relógio."],
		],
		"pierde": [
			["Gracias por todo. Literalmente todo.", "Thanks for everything. Literally everything.", "Obrigado por tudo. Literalmente tudo."],
			["Te dejé el boleto para volver. De nada.", "I left you bus fare home. You're welcome.", "Deixei a passagem pra voltar. De nada."],
		],
	},
	"el_barajador": {
		"intro": [["¡Mezclamos, mezclamos, mezclamos! ¿Listo?", "Shuffle, shuffle, shuffle! Ready?", "Embaralha, embaralha, embaralha! Pronto?"]],
		"azar": [
			["*hace malabares con tres fichas*", "*juggles three tiles*", "*faz malabarismo com três peças*"],
			["Lo que tenés no es lo que vas a tener.", "What you have isn't what you'll have.", "O que você tem não é o que vai ter."],
			["Me encanta el ruido de las fichas mezclándose. ¡Chk-chk-chk!", "I love the sound of shuffling tiles. Chk-chk-chk!", "Adoro o barulho das peças embaralhando. Chk-chk-chk!"],
			["El orden es aburrido.", "Order is boring.", "Ordem é chato."],
			["¿Planeabas algo? Qué lástima.", "Were you planning something? Too bad.", "Estava planejando algo? Que pena."],
			["Un poquito de caos no le hace mal a nadie.", "A little chaos never hurt anyone.", "Um pouquinho de caos não faz mal a ninguém."],
			["Si no te gusta tu mano, esperá un turno.", "Don't like your hand? Wait a turn.", "Não gostou da mão? Espera um turno."],
			["*mezcla el aire con las manos*", "*shuffles the air with his hands*", "*embaralha o ar com as mãos*"],
		],
		"jugada": [
			["¡Eso! Improvisación.", "Yes! Improvisation.", "Isso! Improviso."],
			["Bien adaptado.", "Nicely adapted.", "Bem adaptado."],
			["Ja, y ni sabías que la ibas a tener.", "Ha, and you didn't even know you'd have it.", "Ha, e nem sabia que ia ter essa."],
		],
		"grande": [
			["¡Te mezclé y saliste ganando!", "I shuffled you and you came out ahead!", "Te embaralhei e você saiu ganhando!"],
			["¡El caos te queda bien!", "Chaos suits you!", "O caos combina com você!"],
		],
		"de_una": [["¡De una! ¡Ni me dejaste mezclar!", "In one! You didn't even let me shuffle!", "De uma vez! Nem me deixou embaralhar!"]],
		"habilidad": [
			["¡Chk-chk! Dos tuyas por dos del pozo.", "Chk-chk! Two of yours for two from the pile.", "Chk-chk! Duas suas por duas do monte."],
			["¡Cambio, cambio! Sorpresa.", "Swap, swap! Surprise.", "Troca, troca! Surpresa."],
		],
		"gana": [
			["~~¡Te voy a mezclar los dientes!~~ ¡Bien jugado! Mezclá vos la próxima.", "~~I'll shuffle your teeth!~~ Well played! You shuffle next time.", "~~Vou embaralhar seus dentes!~~ Bem jogado! Você embaralha na próxima."],
			["¡Ganaste con lo que te di! Me siento usado.", "You won with what I gave you! I feel used.", "Você ganhou com o que eu te dei! Me sinto usado."],
		],
		"pierde": [
			["El caos ganó. Como siempre.", "Chaos won. As always.", "O caos ganhou. Como sempre."],
			["Mezclá y volvé a intentar.", "Shuffle and try again.", "Embaralha e tenta de novo."],
		],
	},
	"el_ilusionista": {
		"intro": [["¡Damas y caballeros! Para mi próximo truco... ¡tu derrota!", "Ladies and gentlemen! For my next trick... your defeat!", "Senhoras e senhores! Para o meu próximo truque... sua derrota!"]],
		"azar": [
			["¿Es esta tu ficha? ¿No? ¿Esta? ¿Tampoco?", "Is this your tile? No? This one? Not either?", "Essa é sua peça? Não? Essa? Também não?"],
			["Nada por aquí, nada por allá...", "Nothing up this sleeve, nothing up that one...", "Nada aqui, nada ali..."],
			["*saca una paloma de la galera. Se va volando.*", "*pulls a dove from his hat. It flies away.*", "*tira uma pomba da cartola. Ela sai voando.*"],
			["El secreto está en no mirar las fichas.", "The secret is not looking at the tiles.", "O segredo é não olhar as peças."],
			["Abracadabra, pata de cabra.", "Abracadabra, hocus pocus.", "Abracadabra, pé de cabra."],
			["Un mago nunca revela sus fichas.", "A magician never reveals his tiles.", "Um mágico nunca revela suas peças."],
			["Elegí una ficha, cualquier ficha... no, esa no.", "Pick a tile, any tile... no, not that one.", "Escolha uma peça, qualquer peça... não, essa não."],
			["Mi asistente se fue con el conejo. Larga historia.", "My assistant left with the rabbit. Long story.", "Minha assistente fugiu com o coelho. Longa história."],
		],
		"jugada": [
			["¡Ta-chán! ...ah, fuiste vos.", "Ta-da! ...oh, that was you.", "Tcharam! ...ah, foi você."],
			["Truco viejo, pero funciona.", "Old trick, but it works.", "Truque velho, mas funciona."],
			["Mm. Se te vio el hilo.", "Mm. I saw the string.", "Hum. Deu pra ver o fio."],
		],
		"grande": [
			["¡Eso es magia de verdad!", "That's real magic!", "Isso é mágica de verdade!"],
			["¡¿Cómo lo hiciste?! ¡Contame!", "How did you do that?! Tell me!", "Como você fez isso?! Me conta!"],
		],
		"de_una": [["¡Desaparecí en un solo truco! El truco era tuyo.", "I vanished in a single trick! And it was your trick.", "Desapareci num truque só! E o truque era seu."]],
		"habilidad": [
			["¡Abracadabra! Dos fichas boca abajo.", "Abracadabra! Two tiles face down.", "Abracadabra! Duas peças de cabeça pra baixo."],
			["¿Dónde están los números? ¡Magia!", "Where did the numbers go? Magic!", "Cadê os números? Mágica!"],
		],
		"gana": [
			["~~¡Te voy a serruchar al medio y no te voy a volver a armar!~~ ¡Y ahora... un aplauso para el público!", "~~I'll saw you in half and never put you back together!~~ And now... a round of applause for our volunteer!", "~~Vou te serrar ao meio e nunca mais te montar!~~ E agora... aplausos para o nosso voluntário!"],
			["¡Para mi último truco... desaparezco! *puf*", "For my final trick... I disappear! *poof*", "Para o meu último truque... eu desapareço! *puf*"],
		],
		"pierde": [
			["¡Y la derrota aparece... en tu lado de la mesa!", "And the defeat appears... on your side of the table!", "E a derrota aparece... do seu lado da mesa!"],
			["Gracias, gracias. Sin aplausos, por favor. Bueno, unos pocos.", "Thank you, thank you. No applause, please. Well, a little.", "Obrigado, obrigado. Sem aplausos, por favor. Bom, alguns."],
		],
	},
	"el_escribano": {
		"intro": [["Procedemos. Firme aquí, aquí y aquí. Y no toque nada.", "Let us proceed. Sign here, here and here. And touch nothing.", "Vamos proceder. Assine aqui, aqui e aqui. E não toque em nada."]],
		"azar": [
			["Según el artículo 14, inciso B, esa ficha es mía.", "Per article 14, subsection B, that tile is mine.", "Conforme o artigo 14, inciso B, essa peça é minha."],
			["*sella un papel con fuerza* ¡PAM!", "*stamps a paper hard* BAM!", "*carimba um papel com força* PAM!"],
			["Todo debe quedar asentado. Todo.", "Everything must be recorded. Everything.", "Tudo deve ficar registrado. Tudo."],
			["Tengo candados para cada ocasión.", "I have a padlock for every occasion.", "Tenho cadeado pra toda ocasião."],
			["Lea la letra chica. Es muy chica. Necesita lupa.", "Read the fine print. It's very fine. You'll need a magnifier.", "Leia as letras miúdas. São bem miúdas. Precisa de lupa."],
			["Sin sello, no hay jugada.", "No stamp, no play.", "Sem carimbo, não tem jogada."],
			["La burocracia es un arte.", "Bureaucracy is an art.", "Burocracia é uma arte."],
			["Vuelva mañana con fotocopia del DNI.", "Come back tomorrow with a copy of your ID.", "Volte amanhã com cópia do RG."],
		],
		"jugada": [
			["Consta en actas.", "So noted for the record.", "Consta em ata."],
			["Trámite aprobado. Por ahora.", "Paperwork approved. For now.", "Trâmite aprovado. Por enquanto."],
			["Mm. Faltaría una firma, pero pase.", "Mm. Missing a signature, but fine.", "Hum. Faltou uma assinatura, mas passa."],
		],
		"grande": [
			["¡Esto excede todos los formularios!", "This exceeds every form we have!", "Isso excede todos os formulários!"],
			["¡Necesito un sello más grande!", "I need a bigger stamp!", "Preciso de um carimbo maior!"],
		],
		"de_una": [["¡En un solo trámite! Esto es irregular.", "In a single procedure! This is highly irregular.", "Num trâmite só! Isso é irregular."]],
		"habilidad": [
			["*clic, clic* Dos fichas bajo candado. Es la norma.", "*click, click* Two tiles under lock. Regulations.", "*clique, clique* Duas peças no cadeado. É a norma."],
			["Esas fichas están en trámite. No se usan.", "Those tiles are pending approval. Not usable.", "Essas peças estão em trâmite. Não se usa."],
		],
		"gana": [
			["~~¡Le inicio un juicio por daños y perjuicios hasta la quinta generación!~~ Eh... certifico su victoria. Firme aquí.", "~~I'll sue you for damages down to the fifth generation!~~ Ahem... I certify your victory. Sign here.", "~~Vou te processar por danos até a quinta geração!~~ Hã... certifico sua vitória. Assine aqui."],
			["Victoria registrada. Con sello y todo.", "Victory registered. Stamped and everything.", "Vitória registrada. Com carimbo e tudo."],
		],
		"pierde": [
			["Expediente cerrado.", "File closed.", "Processo encerrado."],
			["Su derrota quedó asentada en el libro. En tinta.", "Your defeat is in the ledger. In ink.", "Sua derrota ficou registrada no livro. A tinta."],
		],
	},
	"el_albanil": {
		"intro": [["Permiso, jefe. Vengo a hacer unos arreglitos en la mesa.", "Excuse me, boss. Just here to do a little work on the table.", "Com licença, chefe. Vim fazer uns reparos na mesa."]],
		"azar": [
			["Esta mesa necesita una ampliación.", "This table needs an extension.", "Esta mesa precisa de uma ampliação."],
			["*silba mientras mezcla cemento*", "*whistles while mixing cement*", "*assobia enquanto mistura cimento*"],
			["Ladrillo sobre ladrillo, ficha sobre ficha.", "Brick by brick, tile by tile.", "Tijolo por tijolo, peça por peça."],
			["El lunes no vengo. El martes tampoco.", "Won't come Monday. Tuesday either.", "Segunda não venho. Terça também não."],
			["¿Quién hizo esta mesa? Está toda torcida.", "Who built this table? It's all crooked.", "Quem fez essa mesa? Está toda torta."],
			["El presupuesto es otro, eh. Surgieron imprevistos.", "The estimate changed, you know. Unforeseen issues.", "O orçamento mudou, viu. Surgiram imprevistos."],
			["Cuidado que está fresco.", "Careful, it's still wet.", "Cuidado que tá fresco."],
			["Dame un rato que hago el asado. Después sigo.", "Gimme a sec to do the barbecue. Then I'll keep going.", "Me dá um tempo que eu faço o churrasco. Depois continuo."],
		],
		"jugada": [
			["Linda terminación.", "Nice finish.", "Bom acabamento."],
			["Eso está bien a plomo.", "That's nice and plumb.", "Isso está bem no prumo."],
			["Mm. Le falta revoque.", "Mm. Needs plastering.", "Hum. Falta reboco."],
		],
		"grande": [
			["¡Se me vino abajo la pared!", "My wall just came down!", "Minha parede desabou!"],
			["¡Eso es obra de arquitecto!", "That's architect-level work!", "Isso é obra de arquiteto!"],
		],
		"de_una": [["¡En una! Y yo que traje cemento para toda la semana.", "In one! And I brought cement for the whole week.", "De uma! E eu trouxe cimento pra semana inteira."]],
		"habilidad": [
			["*pone un ladrillo en la punta* Listo, jefe.", "*lays a brick on the end* All done, boss.", "*coloca um tijolo na ponta* Pronto, chefe."],
			["Un arreglito en la punta. Ahora cambia el número.", "A little fix on the end. Now the number changes.", "Um reparinho na ponta. Agora muda o número."],
		],
		"gana": [
			["~~¡Te tapo la puerta con ladrillos y te dejo adentro!~~ Bueno, jefe... ¿le firmo la conformidad?", "~~I'll brick up your door with you inside!~~ Okay, boss... want me to sign off on the job?", "~~Vou fechar sua porta com tijolo e te deixar lá dentro!~~ Bom, chefe... assino a entrega?"],
			["Me ganó. Me voy a tomar unos mates.", "You beat me. I'm off for some mate.", "Você me ganhou. Vou tomar um chimarrão."],
		],
		"pierde": [
			["Obra terminada. Cobro en efectivo.", "Job's done. Cash only.", "Obra terminada. Só aceito dinheiro."],
			["Le quedó una mesa preciosa. Y perdió.", "You got a lovely table. And lost.", "Ficou uma mesa linda. E você perdeu."],
		],
	},
	"el_barrendero": {
		"intro": [["Permiso, permiso. Vengo a limpiar un poquito.", "Excuse me, excuse me. Just here to tidy up a bit.", "Com licença, com licença. Vim dar uma limpadinha."]],
		"azar": [
			["*barre alrededor de tus pies*", "*sweeps around your feet*", "*varre em volta dos seus pés*"],
			["Esta mesa está llena de fichas. Qué desorden.", "This table is full of tiles. What a mess.", "Esta mesa está cheia de peças. Que bagunça."],
			["Levantá los pies, por favor.", "Lift your feet, please.", "Levanta os pés, por favor."],
			["Encontré un doble cero bajo la mesa. ¿Es tuyo?", "Found a double blank under the table. Yours?", "Achei um zero duplo debaixo da mesa. É seu?"],
			["El polvo no se va solo, pibe.", "Dust doesn't leave on its own, kid.", "A poeira não sai sozinha, garoto."],
			["*silba un tango mientras barre*", "*whistles a tango while sweeping*", "*assobia um tango enquanto varre*"],
			["Limpio, limpio, limpio. Me relaja.", "Clean, clean, clean. It relaxes me.", "Limpa, limpa, limpa. Me relaxa."],
			["No pises lo mojado.", "Don't step on the wet part.", "Não pisa no molhado."],
		],
		"jugada": [
			["Otra ficha más para barrer.", "Another tile to sweep.", "Mais uma peça pra varrer."],
			["Mm. Ya la saco después.", "Mm. I'll clear it later.", "Hum. Depois eu tiro."],
			["Cuidado con las migas.", "Mind the crumbs.", "Cuidado com as migalhas."],
		],
		"grande": [
			["¡Uy! ¡Eso deja mucha mugre!", "Whoa! That leaves a big mess!", "Opa! Isso faz muita sujeira!"],
			["¡No me alcanza la escoba!", "My broom isn't big enough!", "Minha vassoura não dá conta!"],
		],
		"de_una": [["¿Ya? Si ni había empezado a barrer.", "Already? I hadn't even started sweeping.", "Já? Eu nem tinha começado a varrer."]],
		"habilidad": [
			["*fush* Esa punta, a la basura.", "*swish* That end goes in the trash.", "*fuuu* Essa ponta, pro lixo."],
			["Barro un poquito la mesa. Así queda más linda.", "A little sweep of the table. Prettier this way.", "Uma varridinha na mesa. Fica mais bonita."],
		],
		"gana": [
			["~~¡Te barro de la faz de la tierra, mugriento!~~ Ehh... que le vaya bien, señor. Limpito.", "~~I'll sweep you off the face of the earth, you slob!~~ Uh... have a nice day, sir. Nice and clean.", "~~Vou te varrer da face da terra, imundo!~~ É... tenha um bom dia, senhor. Limpinho."],
			["Me ganaste. Ahora limpio yo.", "You beat me. Now I clean up.", "Você ganhou. Agora eu limpo."],
		],
		"pierde": [
			["Listo, la mesa limpita. Y vos también, de fichas.", "Done, the table's spotless. And so are you, of tiles.", "Pronto, a mesa limpinha. E você também, sem peças."],
			["A la pala.", "Into the dustpan.", "Pra pá de lixo."],
		],
	},
}

## Las frases de un Capo en un momento, en el idioma actual (vacío si no tiene).
static func lines(capo_id: String, moment: String) -> Array:
	for table in [FRASES, FRASES_2, FRASES_3, FRASES_4]:
		if table.has(capo_id):
			var raw: Array = table[capo_id].get(moment, [])
			var idx := _lang_index()
			var out: Array = []
			for entry in raw:
				# En español pasa por Lang.t: si está elegido el español neutro, sale en tuteo
				out.append(entry[idx] if idx > 0 and entry.size() > idx else Lang.t(entry[0]))
			return out
	return []


## Una frase al azar (sin repetir la última que dijo ese Capo en ese momento).
static var _last := {}


static func pick(capo_id: String, moment: String) -> String:
	var options := lines(capo_id, moment)
	if options.is_empty():
		return ""
	var key := capo_id + moment
	var i := randi_range(0, options.size() - 1)
	if options.size() > 1 and _last.get(key, -1) == i:
		i = (i + 1) % options.size()
	_last[key] = i
	return options[i]


static func has_capo(capo_id: String) -> bool:
	for table in [FRASES, FRASES_2, FRASES_3, FRASES_4]:
		if table.has(capo_id):
			return true
	return false


static func voice(capo_id: String) -> Array:
	return VOCES.get(capo_id, ["voz", 1.0, "aeiou"])


static func _lang_index() -> int:
	var loc := TranslationServer.get_locale()
	if loc.begins_with("en"):
		return 1
	if loc.begins_with("pt"):
		return 2
	return 0
