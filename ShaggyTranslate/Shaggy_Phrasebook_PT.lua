-- ShaggyTranslate (standalone): when the ShaggyAIO pack is loaded with its own ShaggyTranslate module switched on, this copy
-- stays off (switch that module off in Shaggy_Hub to use this one)
if Shaggy_ModuleIsOn and Shaggy_ModuleIsOn("Translate") then return end
--[[
	ShaggyTranslate Portuguese phrasebooks (new code by Shaggy): English <-> Portuguese, offline, in the same rough
	way as the Spanish one (Shaggy_Phrasebook.lua, which must load first: the English side is shared with it).
	Two phrasebooks are built from the lists below:
	  "br"  Portuguese as written in Brazil:    você + "he" forms, "me ajuda", "estou fazendo", tela, time, ônibus
	  "pt"  Portuguese as written in Portugal:  tu + its own forms, "ajuda-me", "estou a fazer", ecrã, equipa, autocarro
	Where the two differ, an entry gives both:  english=brazil|portugal.  Reading understands both, whichever
	phrasebook is asked for.
	  ShaggyPhrasebookPT.Translate(text, "en", "br")   English -> Portuguese (Brazil)
	  ShaggyPhrasebookPT.Translate(text, "en", "pt")   English -> Portuguese (Portugal)
	  ShaggyPhrasebookPT.Translate(text, "pt", "en")   Portuguese (either) -> English      ("br" works the same)
	  ShaggyPhrasebookPT.Known()                       every Portuguese word it knows
	To add words: extend the lists below. A noun is masculine unless it ends in -a, -ção, -são, -dade or -gem;
	mark the others with :m or :f.
]]
local PT = {}
ShaggyPhrasebookPT = PT
local SHARED = ShaggyPhrasebook and ShaggyPhrasebook.Shared
if not SHARED then return end
local EN_IRREGULAR, CONTRACT, SLANG_EN, VERB_FIRST, ADJ_ESTAR = SHARED.EN_IRREGULAR, SHARED.CONTRACT, SHARED.SLANG_EN, SHARED.VERB_FIRST, SHARED.ADJ_ESTAR

------------------------------------------------------------------------
-- data (all written for this pack; edit freely).  Format: english=portuguese; ...   or   english=brazil|portugal; ...
------------------------------------------------------------------------
local NOUNS = [[
tank=tank:m; healer=healer:m; pleasure=prazer:m; pace=ritmo; rhythm=ritmo; conversation=conversa; vendor=vendedor; seller=vendedor;
trainer=instrutor|treinador; player=jogador; group=grupo; party=grupo; raid=raid:f; guild=guilda; dungeon=masmorra; instance=instância;
boss=boss:m; enemy=inimigo; mob=mob:m; friend=amigo; leader=líder:m; member=membro; character=personagem:m|personagem:f; class=classe:f;
level=nível:m; quest=missão; mission=missão; reward=recompensa; item=item:m; weapon=arma; sword=espada; shield=escudo; armor=armadura;
ring=anel:m; trinket=berloque:m; gem=gema; gold=ouro; silver=prata; money=dinheiro; price=preço; bag=bolsa|saco; bank=banco; mail=correio;
mount=montaria|montada; pet=pet:m|mascote:f; spell=feitiço; skill=habilidade; talent=talento; damage=dano; healing=cura; health=vida; life=vida;
mana=mana:f; buff=buff:m; potion=poção; food=comida; water=água; drink=bebida; portal=portal:m; city=cidade; town=vila; map=mapa:m; zone=zona;
area=área; place=lugar:m|sítio; world=mundo; server=servidor; realm=reino; game=jogo; account=conta; name=nome:m; channel=canal:m;
message=mensagem; whisper=sussurro; chat=chat:m; invite=convite:m; invitation=convite:m; summon=invocação; cooldown=recarga; loot=loot:m;
roll=rolagem|lançamento; achievement=conquista; reputation=reputação; profession=profissão; recipe=receita; material=material:m;
enchant=encantamento; enchanter=encantador; blacksmith=ferreiro; jewelcrafter=joalheiro; alchemist=alquimista:m; tailor=alfaiate:m;
engineer=engenheiro; leatherworker=coureiro|curtidor; miner=minerador|mineiro; herb=erva; ore=minério; cloth=tecido; leather=couro|cabedal:m;
battleground=campo de batalha; arena=arena; honor=honra; team=time:m|equipa; gear=equipamento; set=conjunto; slot=espaço; spot=vaga; time=tempo;
hour=hora; minute=minuto; second=segundo; day=dia:m; night=noite:f; week=semana; month=mês:m; year=ano; moment=momento; thing=coisa;
problem=problema:m; question=pergunta; answer=resposta; idea=ideia; help=ajuda; work=trabalho; job=trabalho; house=casa; home=casa;
family=família; man=homem:m; woman=mulher:f; people=gente:f; person=pessoa; guy=cara:m|tipo; kid=criança|miúdo; brother=irmão:m; sister=irmã;
language=idioma:m|língua; english=inglês:m; spanish=espanhol:m; portuguese=português:m; word=palavra; country=país:m; bug=bug:m; error=erro;
lag=lag:m; update=atualização; rule=regra; turn=vez:f; way=caminho; road=estrada; door=porta; key=chave:f; fire=fogo; ice=gelo; death=morte:f;
fight=luta; war=guerra; horde=horda; alliance=aliança; paladin=paladino; priest=sacerdote:m; shaman=xamã:m; warlock=bruxo; druid=druida:m;
hunter=caçador; rogue=ladino; warrior=guerreiro; mage=mago; death knight=cavaleiro da morte; stat=atributo; state=estado; strength=força;
stamina=vigor:m; agility=agilidade; intellect=intelecto; spirit=espírito; experience=experiência; rest=descanso; break=pausa; luck=sorte:f;
chance=chance:f|hipótese:f; trade=troca; sale=venda; order=ordem:f; number=número; point=ponto; part=parte:f; side=lado; end=fim:m;
start=início; run=run:f; wipe=wipe:m; pull=pull:m; add=add:m; trash=trash:m; auction house=casa de leilões; auction=leilão:m;
main tank=tank principal; off tank=off tank; ready check=ready check; crowd control=controle de grupo|controlo de grupo;
item level=nível de item; gear score=gear score; main spec=spec principal; off spec=off spec;
alternate character=personagem alternativo|personagem alternativa; random group=grupo aleatório; world boss=chefe mundial; addon=addon:m;
add-on=addon:m; test=teste:m; program=programa:m; translator=tradutor; translation=tradução; version=versão; button=botão:m; window=janela;
screen=tela|ecrã:m; command=comando; option=opção; setting=configuração|definição; file=arquivo|ficheiro; folder=pasta; page=página;
site=site:m; link=link:m; video=vídeo; photo=foto:f; phone=celular:m|telemóvel:m; computer=computador; internet=internet:f;
connection=conexão|ligação; client=cliente:m; patch=patch:m; expansion=expansão; event=evento; tournament=torneio; prize=prêmio|prémio;
gift=presente:m|prenda; school=escola; coffee=café:m; beer=cerveja; morning=manhã; afternoon=tarde:f; weekend=fim de semana; truth=verdade;
reason=razão:f; case=caso; example=exemplo; voice=voz:f; sound=som:m; music=música; picture=imagem; build=build:f; spec=spec:f;
rotation=rotação; macro=macro:f; bar=barra; interface=interface:f; mistake=erro; fault=culpa; sentence=frase:f; phrase=frase:f;
christmas=natal:m; birthday=aniversário; holiday=feriado; hunger=fome:f; thirst=sede:f; heat=calor:m; fear=medo; hurry=pressa; sleep=sono;
dream=sonho; love=amor:m; heart=coração:m; head=cabeça; hand=mão:f; eye=olho; face=rosto|cara; body=corpo; foot=pé:m; arm=braço; leg=perna;
back=costas; mouth=boca; hair=cabelo; blood=sangue:m; bone=osso; skin=pele:f; father=pai:m; dad=pai:m; mother=mãe:f; mom=mãe:f; son=filho;
daughter=filha; child=criança; baby=bebê:m|bebé:m; wife=esposa|mulher:f; husband=marido; girlfriend=namorada; boyfriend=namorado;
girl=menina|rapariga; boy=menino|rapaz:m; uncle=tio; aunt=tia; cousin=primo; grandfather=avô:m; grandmother=avó:f; dog=cachorro|cão:m;
cat=gato; horse=cavalo; bird=pássaro; fish=peixe:m; animal=animal:m; dragon=dragão:m; wolf=lobo; bear=urso; spider=aranha; snake=cobra;
car=carro; bus=ônibus:m|autocarro; train=trem:m|comboio; plane=avião:m; ship=navio; boat=barco; street=rua; store=loja; shop=loja;
market=mercado; restaurant=restaurante:m; hospital=hospital:m; church=igreja; office=escritório; room=quarto; kitchen=cozinha;
bathroom=banheiro|casa de banho; bed=cama; table=mesa; chair=cadeira; book=livro; paper=papel:m; pen=caneta; movie=filme:m; song=música;
story=história; news=notícia; weather=tempo; rain=chuva; snow=neve:f; sun=sol:m; moon=lua; star=estrela; sky=céu:m; sea=mar:m; river=rio;
mountain=montanha; forest=floresta; tree=árvore:f; flower=flor:f; stone=pedra; wood=madeira; metal=metal:m; light=luz:f; shadow=sombra;
wind=vento; earth=terra; air=ar:m; storm=tempestade; summer=verão:m; winter=inverno; spring=primavera; fall=outono; monday=segunda;
tuesday=terça; wednesday=quarta; thursday=quinta; friday=sexta; saturday=sábado; sunday=domingo; breakfast=café da manhã|pequeno-almoço;
lunch=almoço; dinner=jantar:m; bread=pão:m; meat=carne:f; chicken=frango; rice=arroz:m; cheese=queijo; milk=leite:m; egg=ovo; fruit=fruta;
apple=maçã; sugar=açúcar:m; salt=sal:m; wine=vinho; juice=suco|sumo; tea=chá:m; student=estudante:m; teacher=professor; doctor=médico;
king=rei:m; queen=rainha; lord=senhor; lady=senhora; knight=cavaleiro; soldier=soldado; army=exército; hero=herói:m; demon=demônio|demónio;
devil=diabo; god=deus:m; angel=anjo; soul=alma; ghost=fantasma:m; monster=monstro; giant=gigante:m; beast=fera; undead=morto-vivo; elf=elfo;
dwarf=anão:m; orc=orc:m; troll=troll:m; human=humano; gnome=gnomo; tauren=tauren:m; castle=castelo; tower=torre:f; cave=caverna;
bridge=ponte:f; temple=templo; village=aldeia; island=ilha; kingdom=reino; land=terra; north=norte:m; south=sul:m; east=leste:m;
west=oeste:m; center=centro; middle=meio; top=topo; bottom=fundo; corner=canto; line=linha; circle=círculo; color=cor:f; size=tamanho;
shape=forma; kind=tipo; type=tipo; half=metade:f; piece=pedaço; pair=par:m; lot=monte:m; total=total:m; amount=quantidade;
discount=desconto; fee=taxa; tip=dica; debt=dívida; deal=acordo; offer=oferta; bid=lance:m|licitação; buyout=arremate:m|compra imediata;
stack=pilha; charge=carga; token=ficha; badge=insígnia; emblem=emblema:m; mark=marca; seal=selo; scroll=pergaminho; glyph=glifo;
bandage=atadura|ligadura; elixir=elixir:m; flask=frasco; totem=totem:m; trap=armadilha; arrow=flecha|seta; bullet=bala; bow=arco;
gun=arma de fogo; staff=cajado; wand=varinha; dagger=adaga; axe=machado; mace=maça; hammer=martelo; spear=lança; helm=elmo; helmet=elmo;
chest=peitoral:m; cloak=capa; boots=botas; gloves=luvas; belt=cinto; pants=calças; shoulder=ombro; neck=pescoço; necklace=colar:m;
wrist=pulso; bracers=braçadeiras; shirt=camisa; tabard=tabardo; threat=ameaça; aggro=aggro:m; range=alcance:m; distance=distância;
speed=velocidade; power=poder:m; energy=energia; rage=raiva; crit=crítico; hit=acerto; haste=aceleração;
armor penetration=penetração de armadura; resistance=resistência; defense=defesa; block=bloqueio; parry=aparo; dodge=esquiva; duel=duelo;
kill=morte:f; corpse=corpo; graveyard=cemitério; spirit healer=curador espiritual; flight=voo; flight path=rota de voo;
hearthstone=pedra de regresso; inn=estalagem; innkeeper=estalajadeiro; guard=guarda:m; npc=npc:m; quest giver=npc da missão;
objective=objetivo; goal=objetivo; step=passo; guide=guia:m; tutorial=tutorial:m; advice=conselho; secret=segredo; joke=piada; lie=mentira;
promise=promessa; favor=favor:m; opinion=opinião:f; choice=escolha; decision=decisão; plan=plano; future=futuro; past=passado;
beginning=começo; history=história; age=idade; birth=nascimento; pain=dor:f; noise=barulho; silence=silêncio; peace=paz:f; fun=diversão;
hobby=hobby:m; sport=esporte:m|desporto; soccer=futebol:m; football=futebol:m; ball=bola; password=senha|palavra-passe:f; email=email:m;
discord=discord:m; stream=stream:f; screenshot=print:m|captura de ecrã; keyboard=teclado; mouse=mouse:m|rato; headset=fone:m|auscultadores;
microphone=microfone:m; mic=microfone:m; camera=câmera|câmara; battery=bateria; power outage=queda de luz|falha de luz; delay=atraso;
queue=fila; timer=temporizador; countdown=contagem regressiva|contagem decrescente; clock=relógio; calendar=calendário; schedule=horário;
meeting=reunião:f; homework=lição de casa|trabalho de casa; exam=prova|exame:m; university=faculdade|universidade; salary=salário;
vacation=férias; trip=viagem; ticket=ingresso|bilhete:m; hotel=hotel:m; beach=praia; park=parque:m; neighborhood=bairro; neighbor=vizinho;
stranger=desconhecido; newbie=novato; noob=noob:m; veteran=veterano; pro=pro:m; cheater=trapaceiro|batoteiro; scammer=golpista:m|burlão:m;
scam=golpe:m|burla; thief=ladrão:m; ninja=ninja:m; spammer=spammer:m; bot=bot:m; hacker=hacker:m; gm=gm:m; game master=mestre de jogo;
admin=admin:m; moderator=moderador; developer=desenvolvedor|programador; community=comunidade; forum=fórum:m; post=post:m;
comment=comentário; vote=voto; rank=rank:m; title=título; officer=oficial:m; recruit=recruta:m; roster=elenco|plantel:m;
application=inscrição|candidatura; requirement=requisito; attunement=sintonização; lockout=bloqueio; phase=fase:f; mechanic=mecânica;
strategy=estratégia; tactic=tática; position=posição; debuff=debuff:m; curse=maldição; poison=veneno; disease=doença; bleed=sangramento;
stun=atordoamento; root=enraizamento; charm=encanto; aura=aura; blessing=bênção:f; absorb=absorção; heal=cura; tick=tick:m; proc=proc:m;
dps=dps:m; hps=hps:m; pvp=pvp:m; pve=pve:m; treasure=tesouro; stuff=coisa; skull=caveira; cross=xis:m|cruz:f; square=quadrado; triangle=triângulo;
diamond=diamante:m; main=main:m; alt=alt:m; united states=estados unidos; usa=eua; brazil=brasil:m; portugal=portugal:m; need=need:m; greed=greed:m;
friends list=lista de amigos; time zone=fuso horário; run=run:f; chief=chefe:m; healer=curador; tank=tanque:m; pet=mascote:f; people=pessoal:m;
]]
local ADJS = [[
good=bom; bad=ruim|mau; big=grande; small=pequeno; little=pequeno; new=novo; old=velho; easy=fácil; hard=difícil; difficult=difícil;
fast=rápido; quick=rápido; slow=lento; ready=pronto; full=cheio; empty=vazio; dead=morto; alive=vivo; busy=ocupado; tired=cansado;
happy=feliz; sad=triste; angry=bravo|zangado; nice=legal|fixe; great=ótimo; awesome=incrível; cool=legal|fixe; perfect=perfeito;
funny=engraçado; fun=divertido; boring=chato|aborrecido; important=importante; possible=possível; impossible=impossível; strong=forte;
weak=fraco; high=alto; low=baixo; long=longo; short=curto; cheap=barato; expensive=caro; rare=raro; epic=épico; legendary=lendário;
common=comum; normal=normal; heroic=heroico; final=final; random=aleatório; main=principal; best=melhor; better=melhor; worse=pior;
worst=pior; first=primeiro; last=último; next=próximo; same=mesmo; different=diferente; correct=correto; wrong=errado; true=verdadeiro;
sure=certo; safe=seguro; dangerous=perigoso; available=disponível; online=online; offline=offline; hot=quente; cold=frio; red=vermelho;
blue=azul; green=verde; black=preto; white=branco; yellow=amarelo; purple=roxo; whole=inteiro; own=próprio; real=real; fake=falso;
crazy=louco|maluco; stupid=estúpido; smart=inteligente; lucky=sortudo; missing=faltando|em falta; open=aberto; closed=fechado; done=feito;
finished=terminado; lost=perdido; daily=diário; weekly=semanal; active=ativo; friendly=amigável; hostile=hostil; magic=mágico;
physical=físico; pretty=bonito; ugly=feio; interesting=interessante; amazing=incrível; strange=estranho; weird=estranho; certain=certo;
clear=claro; equal=igual; calm=calmo; nervous=nervoso; glad=contente; worried=preocupado; broken=quebrado|partido; installed=instalado;
holy=sagrado; free=grátis; welcome=bem-vindo; alone=sozinho; sick=doente; bored=entediado|aborrecido; bugged=bugado; fine=bem; ok=bem;
okay=bem; afk=afk; beautiful=lindo; handsome=bonito; cute=fofo; precious=precioso; lovely=adorável; sweet=doce; kind=gentil;
polite=educado; rude=grosso|malcriado; mean=malvado; evil=maligno; brave=corajoso; shy=tímido; quiet=quieto|calado; loud=barulhento;
serious=sério; honest=honesto; lazy=preguiçoso; poor=pobre; rich=rico; young=jovem; tall=alto; fat=gordo; thin=magro; skinny=magro;
heavy=pesado; light=leve; dark=escuro; bright=brilhante; clean=limpo; dirty=sujo; wet=molhado; dry=seco; warm=morno; fresh=fresco;
bitter=amargo; delicious=delicioso; tasty=gostoso|saboroso; hungry=faminto; thirsty=sedento; sleepy=sonolento; drunk=bêbado;
healthy=saudável; hurt=machucado|magoado; wounded=ferido; scared=assustado; afraid=assustado; surprised=surpreso; confused=confuso;
excited=animado|entusiasmado; proud=orgulhoso; jealous=ciumento; lonely=solitário; single=solteiro; married=casado; pregnant=grávido;
famous=famoso; popular=popular; favorite=favorito; special=especial; simple=simples; complicated=complicado; useful=útil; useless=inútil;
necessary=necessário; late=tarde; early=cedo; recent=recente; modern=moderno; ancient=antigo; huge=enorme; giant=gigante;
tiny=minúsculo; wide=largo; narrow=estreito; deep=profundo; thick=grosso; round=redondo; flat=plano; sharp=afiado; soft=macio;
rough=áspero; smooth=liso; powerful=poderoso; mighty=poderoso; deadly=mortal; immune=imune; invisible=invisível; visible=visível;
hidden=escondido; secret=secreto; public=público; private=privado; personal=pessoal; local=local; foreign=estrangeiro; native=nativo;
american=americano; mexican=mexicano; brazilian=brasileiro; portuguese=português; spanish=espanhol; english=inglês; latin=latino;
european=europeu; second=segundo; third=terceiro; double=duplo; triple=triplo; extra=extra; total=total; complete=completo;
partial=parcial; several=vários; many=muitos; few=poucos; other=outro; another=outro; such=tal; entire=inteiro; general=geral;
specific=específico; exact=exato; similar=parecido; opposite=oposto; average=médio; maximum=máximo; minimum=mínimo; unique=único;
only=único; limited=limitado; unlimited=ilimitado; temporary=temporário; permanent=permanente; instant=instantâneo; ranged=à distância;
melee=corpo a corpo; elite=elite; undead=morto-vivo; cursed=amaldiçoado; damned=maldito; blessed=abençoado; bound=vinculado;
soulbound=vinculado; tradeable=trocável; stackable=empilhável; usable=usável; equipped=equipado; enchanted=encantado; buffed=bufado;
nerfed=nerfado; overpowered=op; laggy=lagado; toxic=tóxico; salty=salgado; chill=tranquilo; relaxed=relaxado; patient=paciente;
impatient=impaciente; careful=cuidadoso; careless=descuidado; guilty=culpado; innocent=inocente; fair=justo; unfair=injusto; legal=legal;
illegal=ilegal; worth=valioso; valuable=valioso; worthless=sem valor; terrible=terrível; horrible=horrível; awful=péssimo;
wonderful=maravilhoso; fantastic=fantástico; incredible=incrível; excellent=excelente; decent=decente; mediocre=medíocre; absurd=absurdo;
ridiculous=ridículo; silly=bobo|tolo; dumb=burro; clever=esperto; wise=sábio; curious=curioso; cool=maneiro|giro; cool=massa; great=top;
]]
local ADJ_PRE = "best better worse worst first last next same good bad"
-- a verb written "x-se" is reflexive; a second word is what it takes after it (gostar de, entrar em)
local VERBS = [[
have=ter; do=fazer; make=fazer; go=ir; come=vir; want=querer; need=precisar de; know=saber; think=achar; believe=acreditar; see=ver;
look=olhar; watch=assistir|ver; look for=procurar; search=procurar; find=encontrar; give=dar; take=pegar|levar; get=conseguir;
bring=trazer; put=colocar; say=dizer; tell=dizer; speak=falar; talk=falar; ask=perguntar; answer=responder; reply=responder;
understand=entender|perceber; learn=aprender; teach=ensinar; play=jogar; win=ganhar; earn=ganhar; lose=perder; kill=matar; die=morrer;
attack=atacar; fight=lutar; defend=defender; heal=curar; tank=tankar; pull=puxar; buff=bufar; resurrect=ressuscitar; summon=sumonar|invocar;
invite=convidar; join=entrar em; leave=sair; exit=sair; quit=sair; enter=entrar em; wait for=esperar; wait=esperar; hope=esperar;
stay=ficar; stop=parar; start=começar; begin=começar; finish=terminar|acabar; end=terminar|acabar; follow=seguir; continue=continuar;
run=correr; walk=andar; move=mover-se; jump=pular|saltar; skip=pular|saltar; fly=voar; ride=montar; use=usar; open=abrir; close=fechar;
buy=comprar; sell=vender; pay=pagar; cost=custar; change=mudar; trade=trocar; send=mandar|enviar; receive=receber; help=ajudar;
work=funcionar; work=trabalhar; try=tentar; love=amar; hate=odiar; farm=farmar; loot=lootar|saquear; roll=rolar|lançar; drop=dropar|largar;
equip=equipar; carry=carregar; wear=vestir; repair=consertar|reparar; craft=craftar|fabricar; enchant=encantar; cast=castar|lançar; hit=acertar;
fail=falhar; miss=errar|falhar; dodge=esquivar; interrupt=interromper; dispel=dissipar; taunt=provocar; kick=expulsar; ban=banir;
report=reportar|denunciar; whisper=sussurrar; call=chamar; read=ler; write=escrever; listen=escutar|ouvir; hear=ouvir; remember=lembrar;
forget=esquecer; live=morar|viver; sleep=dormir; eat=comer; drink=beber; rest=descansar; return=voltar; go back=voltar; come back=voltar;
reset=resetar|reiniciar; restart=reiniciar; check=checar|verificar; choose=escolher; pick=escolher; add=adicionar; remove=remover;
delete=deletar|apagar; share=compartilhar|partilhar; show=mostrar; link=linkar; explain=explicar; mean=significar; pass=passar;
happen=acontecer; spend=gastar; save=salvar|guardar; keep=ficar com; level=upar|subir de nível; lead=liderar; boost=boostar; wipe=wipar;
let=deixar; feel=sentir; seem=parecer; meet=conhecer; turn=virar; clean=limpar; clear=limpar; break=quebrar|partir; fix=arrumar|arranjar;
steal=roubar; install=instalar; download=baixar|descarregar; update=atualizar; test=testar; arrive=chegar; create=criar; study=estudar;
travel=viajar; exist=existir; order=mandar; go up=subir; go down=descer; lower=baixar; translate=traduzir; type=digitar|escrever;
press=apertar|premir; click=clicar; configure=configurar; enable=ativar; disable=desativar; touch=tocar; cook=cozinhar; prefer=preferir;
recommend=recomendar; matter=importar; log in=logar|entrar; log out=deslogar|sair; like=gostar de; sing=cantar; dance=dançar; laugh=rir;
cry=chorar; smile=sorrir; scream=gritar; shout=gritar; yell=gritar; whistle=assobiar; kid=brincar|gozar; joke=brincar|gozar; kiss=beijar; hug=abraçar; marry=casar com;
care=cuidar; worry=preocupar-se; relax=relaxar; enjoy=curtir|aproveitar; suffer=sofrer; hurt=doer; burn=queimar; freeze=congelar;
cut=cortar; push=empurrar; throw=jogar|atirar; catch=pegar|apanhar; grab=agarrar; hold=segurar; lift=levantar; raise=levantar;
climb=escalar; swim=nadar; drive=dirigir|conduzir; fall=cair; sit=sentar-se; stand=ficar de pé; stand in=ficar em; move out=sair; get out=sair; stay out=ficar fora; stay away=ficar longe; wake up=acordar; get up=levantar-se;
go to sleep=ir dormir; shower=tomar banho; wash=lavar; dress=vestir-se; bake=assar; taste=provar; smell=cheirar;
pay attention=prestar atenção; count=contar; measure=medir; weigh=pesar; build=construir; destroy=destruir; draw=desenhar; paint=pintar;
print=imprimir; copy=copiar; paste=colar; record=gravar; stream=transmitir; upload=enviar|carregar; connect=conectar|ligar;
disconnect=desconectar|desligar; log=registrar|registar; register=registrar|registar; sign=assinar; accept=aceitar; decline=recusar;
refuse=recusar; reject=rejeitar; cancel=cancelar; confirm=confirmar; allow=permitir; forbid=proibir; promise=prometer; swear=jurar;
lie=mentir; cheat=trapacear|fazer batota; scam=enganar|burlar; rob=roubar; borrow=pegar emprestado|pedir emprestado; lend=emprestar;
owe=dever; rent=alugar; hire=contratar; fire=demitir|despedir; retire=aposentar-se|reformar-se; visit=visitar; introduce=apresentar;
greet=cumprimentar; thank=agradecer; apologize=pedir desculpas|pedir desculpa; forgive=perdoar; blame=culpar; complain=reclamar|queixar-se;
argue=discutir; discuss=discutir; agree=concordar; disagree=discordar; decide=decidir; plan=planejar|planear; prepare=preparar;
organize=organizar; manage=gerenciar|gerir; control=controlar; command=comandar; obey=obedecer; serve=servir; protect=proteger;
guard=vigiar; rescue=resgatar; escape=escapar; flee=fugir; hide=esconder-se; chase=perseguir; hunt=caçar; fish=pescar;
gather=coletar|recolher; mine=minerar; skin=esfolar; harvest=colher; plant=plantar; grow=crescer; shrink=encolher; increase=aumentar;
decrease=diminuir; reduce=reduzir; improve=melhorar; upgrade=melhorar; solve=resolver; guess=adivinhar; imagine=imaginar; dream=sonhar;
wish=desejar; expect=esperar; doubt=duvidar; wonder=perguntar-se; notice=notar; realize=perceber|aperceber-se; recognize=reconhecer;
compare=comparar; prove=provar; suggest=sugerir; offer=oferecer; request=pedir; ask for=pedir; demand=exigir; require=exigir;
include=incluir; contain=conter; belong=pertencer; depend=depender; deserve=merecer; avoid=evitar; prevent=impedir; ignore=ignorar;
mute=silenciar; block=bloquear; unlock=desbloquear; lock=trancar; bind=vincular; stack=stackar|acumular; split=dividir; divide=dividir;
combine=combinar; mix=misturar; fill=encher; empty=esvaziar; cover=cobrir; hang=pendurar; tie=amarrar|atar; spawn=nascer|aparecer;
respawn=renascer|reaparecer; appear=aparecer; disappear=desaparecer; vanish=sumir|desaparecer; shine=brilhar; explode=explodir;
shoot=atirar|disparar; stab=esfaquear; slash=cortar; smash=esmagar; crush=esmagar; stun=stunar|atordoar; silence=silenciar;
root=enraizar; slow=desacelerar|abrandar; snare=prender; fear=assustar; charm=encantar; curse=amaldiçoar; bless=abençoar;
cleanse=purificar; purge=purgar; absorb=absorver; reflect=refletir; resist=resistir; parry=aparar; charge=investir; rush=correr;
hurry=apressar-se|despachar-se; sneak=esgueirar-se; stealth=ficar furtivo; mount=montar; dismount=desmontar;
teleport=teleportar|teletransportar; port=teleportar|teletransportar; release=liberar|libertar; revive=reviver; ress=ressuscitar;
zerg=zergar; kite=kitar; nuke=nukar; burst=burstar; focus=focar em; switch=trocar; swap=trocar; assist=ajudar; mark=marcar;
target=selecionar; aim=mirar|apontar; aggro=pegar aggro|ganhar aggro; ninja=ninjar; reserve=reservar; bid=dar lance|licitar;
auction=leiloar; post=postar|publicar; list=listar; gamble=apostar; bet=apostar; grind=grindar|farmar; quest=fazer missões;
explore=explorar; discover=descobrir; complete=completar; turn in=entregar; deliver=entregar; collect=coletar|recolher;
pick up=pegar|apanhar; abandon=abandonar; track=rastrear|seguir; scout=explorar; raid=fazer raid; look at=olhar para; get there=chegar lá;
get here=chegar aqui; get to=chegar a; sound=soar; work on=trabalhar em; test out=testar; try out=testar|experimentar; check out=ver;
help out=ajudar; find out=descobrir; figure out=resolver; recruit=recrutar; level up=upar|subir de nível; kick=kickar; cast=conjurar; need=necessitar;
think=pensar; find=achar; kid=zoar; tease=zoar; put=botar; talk=conversar; tell=contar; send=enviar; fix=consertar; take=tirar; look=ver;
]]
-- Portuguese verbs that take "a" before a following verb
local VERB_A = "começar aprender ajudar voltar ensinar"

-- Portuguese irregular verbs:  infinitive|pres=eu,tu,ele,nós,eles|pret=...|imperf=...|ger=|part=|imp=
local IRREGULAR = [[
ser|pres=sou,és,é,somos,são|pret=fui,foste,foi,fomos,foram|imperf=era,eras,era,éramos,eram|part=sido|imp=seja;
estar|pres=estou,estás,está,estamos,estão|pret=estive,estiveste,esteve,estivemos,estiveram|imp=esteja;
ter|pres=tenho,tens,tem,temos,têm|pret=tive,tiveste,teve,tivemos,tiveram|imperf=tinha,tinhas,tinha,tínhamos,tinham|imp=tem;
ir|pres=vou,vais,vai,vamos,vão|pret=fui,foste,foi,fomos,foram|imperf=ia,ias,ia,íamos,iam|ger=indo|part=ido|imp=vai;
vir|pres=venho,vens,vem,vimos,vêm|pret=vim,vieste,veio,viemos,vieram|imperf=vinha,vinhas,vinha,vínhamos,vinham|ger=vindo|part=vindo|imp=vem;
fazer|pres=faço,fazes,faz,fazemos,fazem|pret=fiz,fizeste,fez,fizemos,fizeram|part=feito|imp=faz;
poder|pres=posso,podes,pode,podemos,podem|pret=pude,pudeste,pôde,pudemos,puderam;
querer|pres=quero,queres,quer,queremos,querem|pret=quis,quiseste,quis,quisemos,quiseram;
saber|pres=sei,sabes,sabe,sabemos,sabem|pret=soube,soubeste,soube,soubemos,souberam;
dizer|pres=digo,dizes,diz,dizemos,dizem|pret=disse,disseste,disse,dissemos,disseram|part=dito|imp=diz;
dar|pres=dou,dás,dá,damos,dão|pret=dei,deste,deu,demos,deram|imp=dá;
ver|pres=vejo,vês,vê,vemos,veem|pret=vi,viste,viu,vimos,viram|part=visto;
trazer|pres=trago,trazes,traz,trazemos,trazem|pret=trouxe,trouxeste,trouxe,trouxemos,trouxeram|imp=traz;
haver|pres=hei,hás,há,havemos,hão;
sair|pres=saio,sais,sai,saímos,saem|pret=saí,saíste,saiu,saímos,saíram;
cair|pres=caio,cais,cai,caímos,caem|pret=caí,caíste,caiu,caímos,caíram;
perder|pres=perco,perdes,perde,perdemos,perdem;
pedir|pres=peço,pedes,pede,pedimos,pedem;
medir|pres=meço,medes,mede,medimos,medem;
ouvir|pres=ouço,ouves,ouve,ouvimos,ouvem;
dormir|pres=durmo,dormes,dorme,dormimos,dormem;
seguir|pres=sigo,segues,segue,seguimos,seguem;
conseguir|pres=consigo,consegues,consegue,conseguimos,conseguem;
perseguir|pres=persigo,persegues,persegue,perseguimos,perseguem;
sentir|pres=sinto,sentes,sente,sentimos,sentem;
mentir|pres=minto,mentes,mente,mentimos,mentem;
preferir|pres=prefiro,preferes,prefere,preferimos,preferem;
sugerir|pres=sugiro,sugeres,sugere,sugerimos,sugerem;
servir|pres=sirvo,serves,serve,servimos,servem;
vestir|pres=visto,vestes,veste,vestimos,vestem;
refletir|pres=reflito,refletes,reflete,refletimos,refletem;
ler|pres=leio,lês,lê,lemos,leem|pret=li,leste,leu,lemos,leram;
rir|pres=rio,ris,ri,rimos,riem|pret=ri,riste,riu,rimos,riram;
sorrir|pres=sorrio,sorris,sorri,sorrimos,sorriem|pret=sorri,sorriste,sorriu,sorrimos,sorriram;
subir|pres=subo,sobes,sobe,subimos,sobem;
fugir|pres=fujo,foges,foge,fugimos,fogem;
sumir|pres=sumo,somes,some,sumimos,somem;
cobrir|pres=cubro,cobres,cobre,cobrimos,cobrem|part=coberto;
descobrir|pres=descubro,descobres,descobre,descobrimos,descobrem|part=descoberto;
construir|pres=construo,constróis,constrói,construímos,constroem;
destruir|pres=destruo,destróis,destrói,destruímos,destroem;
odiar|pres=odeio,odeias,odeia,odiamos,odeiam;
conter|pres=contenho,conténs,contém,contemos,contêm|pret=contive,contiveste,conteve,contivemos,contiveram;
doer|pres=doo,dóis,dói,doemos,doem;
abrir|part=aberto; escrever|part=escrito; ganhar|part=ganho; gastar|part=gasto; pagar|part=pago; aceitar|part=aceito;
entregar|part=entregue; salvar|part=salvo; limpar|part=limpo; morrer|part=morto; matar|part=morto; resolver|part=resolvido;
]]

-- other words
local WORDS = [[
and=e; or=ou; but=mas; because=porque; if=se; when=quando; while=enquanto; then=então; so=então; that=que; than=que; with=com;
without=sem; for=para; to=para; from=de; of=de; in=em; on=em; at=em; by=por; about=sobre; near=perto de; inside=dentro de; outside=fora de;
behind=atrás de; after=depois de; before=antes de; until=até; between=entre; against=contra; during=durante; here=aqui; there=lá|ali;
now=agora; later=depois; soon=logo|em breve; today=hoje; tomorrow=amanhã; yesterday=ontem; tonight=hoje à noite|esta noite;
always=sempre; never=nunca; sometimes=às vezes; again=de novo|outra vez; also=também; too=também; only=só; just=só; very=muito;
really=mesmo; more=mais; less=menos; much=muito; all=tudo; everything=tudo; nothing=nada; something=algo|alguma coisa;
anything=algo|alguma coisa; someone=alguém; anyone=alguém; anybody=alguém; somebody=alguém; everyone=todos|toda a gente;
everybody=todos|toda a gente; nobody=ninguém; who=quem; what=o que; where=onde; why=por que|porque; how=como; which=qual; yes=sim;
no=não; not=não; well=bem; almost=quase; already=já; still=ainda; yet=ainda; maybe=talvez; up=para cima; down=para baixo;
left=esquerda; right=direita; back=atrás; together=juntos; slowly=devagar; quickly=rápido|depressa; each=cada; every=cada; both=ambos;
enough=suficiente; one=um; two=dois; three=três; four=quatro; five=cinco; six=seis; seven=sete; eight=oito; nine=nove; ten=dez;
hundred=cem; thousand=mil; ok=ok; okay=ok; please=por favor; thanks=valeu|obrigado; sorry=desculpa; hello=oi|olá; hi=oi|olá;
hey=ei|olá; bye=tchau|adeus; late=tarde; early=cedo; far=longe; fast=rápido; mine=meu; yours=seu|teu; lol=kkk|lol; haha=kkk|haha;
else=mais; ago=atrás; perhaps=talvez; probably=provavelmente; obviously=obviamente; actually=na verdade; finally=finalmente;
suddenly=de repente; usually=normalmente; often=muitas vezes; rarely=raramente; ever=alguma vez; once=uma vez; twice=duas vezes;
around=ao redor|à volta; through=através de; across=através de; along=ao longo de; under=embaixo de|debaixo de;
over=em cima de|por cima de; above=acima de; below=abaixo de; next to=ao lado de; in front of=na frente de|à frente de;
toward=em direção a; towards=em direção a; since=desde; although=embora; though=embora; however=porém|no entanto;
instead=em vez disso; unless=a menos que; whether=se; either=qualquer um; neither=nenhum; none=nenhum; any=algum; some=alguns;
whatever=tanto faz; whenever=quando quiser; wherever=onde quiser; anyway=de qualquer jeito|de qualquer maneira; otherwise=senão;
therefore=portanto; especially=especialmente; exactly=exatamente; totally=totalmente; completely=completamente;
absolutely=com certeza|absolutamente; definitely=com certeza|definitivamente; seriously=sério|a sério; honestly=sinceramente;
basically=basicamente; literally=literalmente; quite=bem|bastante; pretty=bem|bastante; kinda=meio; even=até; ahead=na frente|à frente;
forward=para frente|para a frente; away=longe; nowhere=lugar nenhum|lado nenhum; somewhere=algum lugar|algum lado;
everywhere=todo lugar|todo o lado; anywhere=qualquer lugar|qualquer lado; eleven=onze; twelve=doze; twenty=vinte; thirty=trinta;
forty=quarenta; fifty=cinquenta; million=milhão; zero=zero; half=meio; wow=uau; oops=ops; sir=senhor; goodbye=tchau|adeus;
damn=droga|bolas; hell=inferno;
]]
-- Portuguese words that only matter when reading Portuguese (write them with or without their accents)
local PT_WORDS = [[
do=of the; da=of the; dos=of the; das=of the; no=in the; na=in the; nas=in the; ao=to the; aos=to the; pelo=for the; pela=for the;
pelos=for the; pelas=for the; num=in a; numa=in a; dum=of a; duma=of a; neste=in this; nesta=in this; nesse=in that; nessa=in that;
deste=of this; desta=of this; desse=of that; dessa=of that; disso=of that; disto=of this; nisso=in that; nisto=in this; daqui=from here;
dali=from there; dai=from there; dele=his; dela=her; deles=their; delas=their; comigo=with me; contigo=with you; conosco=with us;
connosco=with us; isso=that; isto=this; aquilo=that; tao=so; pois=well; ai=there; la=there; ali=there; ca=here; aqui=here;
haha=haha; rsrs=haha; tambem=also; tampouco=neither; ainda=still; ja=already; ha=there is; mais=more; muito=very; muita=a lot of;
muitos=many; muitas=many; todos=all; todas=all; toda=all; todo=all; tudo=everything; algum=some; alguma=some; ninguem=nobody;
alem=besides; logo=soon; depois=later; talvez=maybe; claro=of course; beleza=ok; bom=good; obrigado=thanks; obrigada=thanks;
valeu=thanks; oi=hi; ola=hello; tchau=bye; adeus=goodbye; desculpa=sorry; desculpe=sorry; foi mal=my bad; favor=favor; falta=missing;
faltam=missing; um=a; uma=a; uns=some; umas=some; qual=which; quem=who; onde=where; aonde=where; quanto=how much; quantos=how many;
quantas=how many; porque=because; nada=nothing; so=only; somente=only; apenas=only; sobre=about; entre=between; para=for; sem=without;
com=with; de=of; em=in; que=that; se=if; quando=when; a=to; e=and; ou=or; mas=but; sim=yes; nao=no; muito=very; cade=where is; boas=hello; por=for; nalgum=in some; nalguma=in some; nalguns=in some; numas=in some; mim=me; ti=you; si=you; nada=nothing;
linda=beautiful; natal=christmas; niver=birthday; fome=hunger; sede=thirst; calor=heat; droga=damn;
merda=crap; porra=damn; caralho=damn; caramba=wow; nossa=wow; eita=whoa; vish=whoa; vixi=whoa; oxe=whoa; tomara=hopefully;
oxala=hopefully; assim=like this; enquanto=while; embora=although; senao=otherwise; nem=nor;
demais=too much; bastante=quite; pouco=little; pouca=little; poucos=few; poucas=few; tanto=so much; tanta=so much; tantos=so many;
cada=each; qualquer=any; nenhum=no; nenhuma=no; outro=another; outra=another; outros=others; outras=others; mesmo=same; mesma=same;
senhor=sir; senhora=madam; amigos=friends; amiga=friend; galera=guys; pessoal=guys; gente=people; malta=guys; mano=bro; cara=dude;
pa=man; irmao=brother; parceiro=buddy; brother=bro; olha=look; diz=tell me; vem=come; bora=let's go;
vamo=let's go; vambora=let's go; partiu=let's go; simbora=let's go; toma=take; anda=come on; cuidado=careful; ajuda=help;
socorro=help; saude=cheers; sorte=luck; animo=cheer up; parabens=congratulations; bem-vindo=welcome; bem-vinda=welcome;
saudacoes=greetings; ate=until; verdade=true; certo=right; mentira=lie; obvio=obviously; exato=exactly; igual=same; otimo=great;
perfeito=perfect; pronto=ready; pronta=ready; okey=ok; fechou=deal; combinado=deal; tranquilo=no problem; suave=no problem; top=great;
show=great; massa=cool; daora=cool; maneiro=cool; legal=cool; fixe=cool; giro=nice; bue=very; ya=yes; isso ai=that's it;
ei=hey; opa=hey; salve=hey; fala=hey; eae=what's up; eai=what's up; iae=what's up; ne=right; entao=so;
tipo=like; tudo bem=all good; de boa=all good; por favor=please; agora=now; hoje=today; amanha=tomorrow; ontem=yesterday;
sempre=always; nunca=never; aqui=here; junto=together; juntos=together; devagar=slowly; rapido=fast; cedo=early; tarde=late;
longe=far; perto=near; dentro=inside; fora=outside; antes=before; durante=during; contra=against; desde=since; ate logo=see you later;
]]
-- whole phrases (matched before anything else, in both directions). A ">" at the end: a verb follows.
local PHRASES = [[
good morning=bom dia; good afternoon=boa tarde; good evening=boa noite; good night=boa noite; see you=até mais|até logo;
thanks for=valeu por|obrigado por; thank you for=obrigado por; see you later=até mais|até logo; see you tomorrow=até amanhã;
thank you=obrigado; thank you very much=muito obrigado; thanks a lot=valeu mesmo|muito obrigado; you are welcome=de nada;
no problem=sem problema|sem problema; excuse me=com licença; my bad=foi mal|erro meu; how are you=tudo bem|como estás;
what is up=e aí|então; i am fine=estou bem; nice to meet you=prazer; welcome back=bem-vindo de volta; good luck=boa sorte;
have fun=divirta-se|diverte-te; good job=bom trabalho; well played=bem jogado; good game=bom jogo; congratulations=parabéns;
of course=claro; i do not know=não sei; i know=eu sei; i do not understand=não entendi|não percebi;
i do not speak portuguese=não falo português; do you speak english=você fala inglês|falas inglês;
do you speak portuguese=você fala português|falas português; i speak a little portuguese=falo um pouco de português;
one moment=um momento; one second=um segundo; wait a moment=espera um pouco;  i am back=voltei;
i am coming=já vou|já vou; my name is=meu nome é|o meu nome é; what is your name=qual é o seu nome|como te chamas;
 let us go=vamos; come on=vamos lá|anda lá; right now=agora mesmo; at the moment=no momento|de momento;
never mind=deixa pra lá|esquece; it does not matter=não importa; i do not care=não ligo|não me importa; no way=de jeito nenhum|nem pensar;
me too=eu também; me neither=eu também não|eu também não; where are you=onde você está|onde estás;
where are you from=de onde você é|de onde és; how much=quanto; how many=quantos; how much is it=quanto custa; too much=demais;
a little=um pouco; a bit=um pouco; all right=tudo bem|está bem; i think so=acho que sim;
i do not think so=acho que não; just kidding=brincadeira|estou a brincar; by the way=aliás|já agora; in my opinion=na minha opinião;
to be honest=pra ser sincero|para ser sincero; let me know=me avisa|avisa-me; for real=sério|a sério; out of mana=sem mana;
are you ready=você está pronto|estás pronto; i am ready=estou pronto; best in slot=melhor do slot; for free=de graça|de borla;
want to trade=quero trocar; one more time=mais uma vez; be careful=cuidado; watch out=cuidado; do not move=não se mexe|não te mexas;
do not worry=não se preocupe|não te preocupes; hurry up=anda logo|despacha-te; calm down=calma; thank you for the group=obrigado pelo grupo;
what happened=o que aconteceu|o que se passou; what do you need=o que você precisa|de que precisas;
what are you doing=o que você está fazendo|o que estás a fazer; how about you=e você|e tu; i agree=concordo; i would like=eu gostaria de|gostava de;
with me=comigo; with you=com você|contigo; i am sorry=sinto muito|desculpa; what time=que horas|a que horas; last spot=última vaga;
i have to go=tenho que ir|tenho de ir; this is=isso é|isto é; that is=isso é; that was=isso foi; it was=foi; what the hell=que diabos|que raio;
what the heck=que diabos|que raio; merry christmas=feliz natal; happy new year=feliz ano novo; happy birthday=feliz aniversário|parabéns;
happy holidays=boas festas; i am cold=estou com frio|tenho frio; i am hot=estou com calor|tenho calor; i am hungry=estou com fome|tenho fome;
i am thirsty=estou com sede|tenho sede; i am sleepy=estou com sono|tenho sono; i am scared=estou com medo|tenho medo;
i am in a hurry=estou com pressa|tenho pressa; i am lucky=tenho sorte; you are right=você tem razão|tens razão;
you are wrong=você está errado|estás enganado; i am right=tenho razão; it is hot=está quente|está calor; it is cold=está frio;
how old are you=quantos anos você tem|quantos anos tens; i am bored=estou entediado|estou aborrecido; it is boring=é chato|é uma seca;
i am tired=estou cansado; i love you=te amo|amo-te; i miss you=saudades|tenho saudades tuas; i like you=gosto de você|gosto de ti;
what does that mean=o que isso significa|o que é que isso significa; what does it mean=o que significa; what do you mean=como assim;
i mean=quer dizer; have a nice day=tenha um bom dia|tem um bom dia; have a good day=tenha um bom dia|tem um bom dia;
have a good night=boa noite pra você|boa noite para ti; take care=se cuida|cuida-te; sleep well=durma bem|dorme bem;
get well soon=melhoras; no worries=sem problemas|na boa; it is fine=tudo bem|está tudo bem; it is ok=tudo bem|está tudo bem;
i am almost done=estou quase terminando|estou quase a acabar; almost there=quase lá; of course not=claro que não; this way=por aqui;
that way=por ali; in english=em inglês; in portuguese=em português; how do you say=como se diz; what is this=o que é isso|o que é isto;
what is that=o que é aquilo; who are you=quem é você|quem és tu; who is it=quem é; i am from=sou de|sou de;
where do you live=onde você mora|onde moras; i live in=moro em; what time is it=que horas são; see you soon=até logo|até já;
until next time=até a próxima|até à próxima; how is it going=como vai|como vai isso;
how are things=como vão as coisas; all good=tudo certo|tudo bem; not much=nada demais|nada de especial; same here=eu também;
you too=você também|tu também; same to you=igualmente; nice one=boa; well done=muito bem; good idea=boa ideia; who knows=quem sabe;
it depends=depende; what for=pra quê|para quê; so what=e daí|e então; i am going to sleep=vou dormir; i am going to eat=vou comer;
i have to work=tenho que trabalhar|tenho de trabalhar; i am at work=estou no trabalho; i am busy=estou ocupado; i am free=estou livre;
i am new=sou novo; i am new here=sou novo aqui; i am learning=estou aprendendo|estou a aprender;
i am learning portuguese=estou aprendendo português|estou a aprender português; my portuguese is bad=meu português é ruim|o meu português é mau;
my english is bad=meu inglês é ruim|o meu inglês é mau; can you repeat=pode repetir|podes repetir; i did not understand=não entendi|não percebi;
do you need help=precisa de ajuda|precisas de ajuda; can you help me=pode me ajudar|podes ajudar-me;
can i help=posso ajudar; can i join=posso entrar; can i come=posso ir; do you want to play=quer jogar|queres jogar;
do you want to come=quer vir|queres vir; need dps=preciso de dps; last boss=último boss; first boss=primeiro boss; next boss=próximo boss;
one more boss=mais um boss; full group=grupo cheio; group is full=o grupo está cheio; link achievement=linka a conquista;
whisper me=me chama no privado|manda-me mensagem; invite please=convida por favor; thanks for the help=valeu pela ajuda|obrigado pela ajuda;
thanks for everything=valeu por tudo|obrigado por tudo; thanks for the run=valeu pela run|obrigado pela run;
thanks for the invite=valeu pelo convite|obrigado pelo convite; sorry for the wait=desculpa a demora; sorry i am late=desculpa o atraso;
my connection is bad=minha conexão está ruim|a minha ligação está má; i got disconnected=caí|fui abaixo; i have lag=estou com lag|tenho lag;
i am lagging=estou com lag|tenho lag; i have to leave=tenho que sair|tenho de sair; i need to go=preciso ir|tenho de ir;
last one=o último; that is all=é só isso|é só isso; that is it=é isso aí|é isso; i am new to=sou novo em; come here=vem aqui|anda cá;
leave me alone=me deixa em paz|deixa-me em paz; trust me=confia em mim; shut up=cala a boca|cala-te; go away=vai embora|vai-te embora;
how much is the=quanto custa o;
]]
-- phrases that only hold one way: English to Portuguese ...
local PHRASES_EN = [[
let us=vamos >; be right back=já volto; long time no see=quanto tempo|há quanto tempo; from the united states=dos estados unidos; the united states=os estados unidos; from brazil=do brasil; from portugal=de portugal;
i am on my way=estou a caminho; i am almost there=estou quase chegando|estou quase a chegar; my internet is bad=minha internet está ruim|a minha internet está má;
move out of=sai de; get out of=sai de; stay out of=fica fora de; out of=fora de; next to=ao lado de; in front of=na frente de|à frente de; on weekends=nos fins de semana; every day=todo dia|todos os dias;
every week=toda semana|todas as semanas; talk to you later=até mais|até logo; have a good one=até mais|fica bem;
i am glad i could help=que bom que pude ajudar|ainda bem que pude ajudar; glad to help=fico feliz em ajudar|fico contente por ajudar; on my way=a caminho; take your time=sem pressa; when you are ready=quando estiver pronto|quando estiveres pronto;
nice job=bom trabalho; nice work=bom trabalho; you can have it=pode ficar|podes ficar; can i roll need=posso dar need; can i need=posso dar need;
roll need=dar need; roll greed=dar greed; go ahead=vai em frente|força; thank you so much=muito obrigado; thanks so much=muito obrigado;
so much=tanto; at night=à noite; in the morning=de manhã; in the afternoon=à tarde; on monday=na segunda; on tuesday=na terça;
on wednesday=na quarta; on thursday=na quinta; on friday=na sexta; on saturday=no sábado; on sunday=no domingo; on the weekend=no fim de semana;
for it=por isso; for this=por isso|por isto; for that=por isso; how long=quanto tempo; deal=fechado|combinado $; nice=boa $; cool=legal|fixe $;
same=eu também $; done=pronto $; right=certo $; exactly=isso mesmo $; really=sério|a sério $; add me=me adiciona|adiciona-me; a lot=muito; a lot of=muito; there is=tem|há; there are=tem|há; is there=tem|há; are there=tem|há;
there is no=não tem|não há; there are no=não tem|não há; why not=por que não|porque não; first time=primeira vez; last time=a última vez; next time=a próxima vez;
this time=desta vez; every time=toda vez|todas as vezes; each time=cada vez; many times=muitas vezes; how many times=quantas vezes;
on time=na hora|a horas; a long time=muito tempo; good job everyone=bom trabalho pessoal|bom trabalho malta;
thanks everyone=valeu pessoal|obrigado a todos; thank you everyone=obrigado pessoal|obrigado a todos; thanks all=valeu pessoal|obrigado a todos;
hello everyone=oi pessoal|olá a todos; hi everyone=oi pessoal|olá a todos; hi all=oi pessoal|olá a todos; hello all=oi pessoal|olá a todos;
bye everyone=tchau pessoal|adeus a todos; good night everyone=boa noite pessoal|boa noite a todos;
good morning everyone=bom dia pessoal|bom dia a todos; good luck everyone=boa sorte pessoal|boa sorte a todos;
what level are you=qual é o seu nível|que nível és; how about now=e agora; what about now=e agora; what about you=e você|e tu;
how about=que tal; what about=e; how does it look=como ficou|como está; how does this look=como ficou isso|como está isto;
how does that look=como ficou isso|como está isso; makes sense=faz sentido; does this make sense=isso faz sentido|isto faz sentido;
does that make sense=isso faz sentido; does it make sense=faz sentido; how does it sound=como soa; sounds good=parece bom|parece bem;
looks good=ficou bom|está bom; which one=qual; for a minute=por um minuto; for a moment=por um momento;
for a while=por um tempo|por um bocado; for now=por enquanto; for a second=por um segundo; i am late=estou atrasado;
you are late=você está atrasado|estás atrasado; too late=tarde demais; too early=cedo demais; too many=demais;
what does this mean=o que isso significa|o que é que isto significa; stop it=para com isso|para com isso; keep going=continua;
keep it up=continua assim; no more=chega; not yet=ainda não; not now=agora não; not anymore=não mais|já não; not me=eu não;
not bad=nada mal; no idea=sei lá|não faço ideia; i am not ready=não estou pronto; not ready=não estou pronto;
my first time=minha primeira vez|a minha primeira vez; you are too late=você chegou tarde demais|chegaste tarde demais;
see you next time=até a próxima|até à próxima; your first time=sua primeira vez|a tua primeira vez;
]]
-- ... and Portuguese to English (written without accents)
local PHRASES_PT = [[
vamos la=let's go; vamos=let's go; nao ha=there is no; onde fica=where is;
onde ficam=where are; onde tem=where is there; conseguimos=we did it $; consegui=I did it $; valeu pelo=thanks for the; valeu pela=thanks for the;
obrigado pelo=thanks for the; obrigado pela=thanks for the; obrigada pelo=thanks for the; obrigada pela=thanks for the; bora la=let's go; o que=what; por que=why; por que nao=why not $; porque nao=why not $;
mais tarde=later; mais ou menos=more or less; que bom=great; que legal=cool; que fixe=cool; que pena=what a pity; que droga=damn;
que isso=no worries; ainda nao=not yet; agora nao=not now; nada mal=not bad; de novo=again; outra vez=again; uma vez=once;
primeira vez=first time; ultima vez=last time; proxima vez=next time; desta vez=this time; cada vez=every time; toda vez=every time;
as vezes=sometimes; de nada=you are welcome; por nada=you are welcome; imagina=you are welcome; a todos=everyone; tudo bem=all good;
tudo bom=all good; tudo certo=all good; tudo tranquilo=all good; ta bom=ok; esta bem=ok; ta bem=ok; ta certo=ok; pode ser=sure;
com certeza=for sure; sei la=no idea; nao faco ideia=no idea; sem ideia=no idea; para com isso=stop it; chega=enough;
continua assim=keep it up; um pouco=a little; um bocado=a bit; por enquanto=for now; agora mesmo=right now; ate ja=see you soon;
ate mais=see you; ate logo=see you later; ate amanha=see you tomorrow; bom dia=good morning; boa tarde=good afternoon;
boa noite=good night; muito obrigado=thank you very much; muito obrigada=thank you very much; obrigado por=thanks for;
obrigada por=thanks for; valeu por=thanks for; foi mal=my bad; desculpa ai=sorry; com licenca=excuse me; a gente=we;
toda a gente=everyone; todo mundo=everyone; o pessoal=everyone; a malta=everyone; alguem ai=anyone there; tem alguem=is anyone there;
tem vaga=is there a spot; tem como=is it possible to; da pra=is it possible to; faz sentido=makes sense; andas a procura de=are you looking for; ando a procura de=I am looking for; anda a procura de=is looking for;
faco de=play as; fazer de=play as; fazes de=play as; faz de=plays as;
pode ficar com ele=you can keep it; podes ficar com ele=you can keep it; pode ficar com isso=you can keep it; podes ficar com isso=you can keep it;
fica com ele=keep it; fica com isso=keep it; onde e que=where; quem e que=who; o que e que=what; como e que=how; quando e que=when;
porque e que=why; por que e que=why; quanto e que=how much; foi abaixo=got disconnected; foste abaixo=you got disconnected; vou abaixo=I am going offline;
ja venho=I'll be right back; uma seca=boring; que seca=how boring; ta de brincadeira=are you kidding; so pode estar brincando=you must be kidding; sem pressa=no rush; quando estiver pronto=when you are ready; quando estiveres pronto=when you are ready;
quando quiser=whenever you want; quando quiseres=whenever you want; quando puder=when you can; quando puderes=when you can; se quiser=if you want;
se quiseres=if you want; se puder=if you can; se puderes=if you can; pode ficar=you can keep it; podes ficar=you can keep it; pode=go ahead $;
podes=go ahead $; pode sim=yes you can $; dar need=roll need; dar greed=roll greed; daqui a pouco=in a bit; daqui a bocado=in a bit; mais uma=one more;
mais um=one more; mais uma vez=one more time; faz quanto tempo que=how long; ha quanto tempo que=how long; faz quanto tempo=how long;
ha quanto tempo=how long; quanto tempo=how long; de noite=at night; a noite=at night; hoje a noite=tonight; de manha=in the morning;
de tarde=in the afternoon; fechado=deal $; combinado=deal $; pelo correio=by mail; por correio=by mail; obrigado mesmo=thanks a lot;
valeu mesmo=thanks a lot; muito obrigado mesmo=thank you very much; nao fui eu=it wasn't me; fui eu=it was me; foi ele=it was him;
foi ela=it was her; foi voce=it was you; sou eu=it's me; vou ali=I'll be right there; to chegando=I am almost there; estou chegando=I am almost there;
estou a chegar=I am almost there; ja to indo=I am coming; ja vou indo=I am leaving; vou nessa=I am leaving; fui=I am off $; to fora=I am out;
to dentro=I am in; conta comigo=count me in; pode contar comigo=count me in; nem a pau=no way; com certeza=for sure; ta ligado=you know;
fica a vontade=feel free; fique a vontade=feel free; bom proveito=enjoy; boa sorte ai=good luck; se cuida=take care; cuida-te=take care; e agora=how about now $; que tal=how about; como ficou=how does it look; tem que=have to; ter que=have to; tenho que=I have to;
tenho de=I have to; preciso de=I need; precisa de=needs; precisamos de=we need; procuro=looking for; procurando=looking for;
a procura de=looking for; vendo=selling ^; compro=buying ^; troco=trading ^; preciso ir=I have to go; tenho que ir=I have to go;
tenho de ir=I have to go; ja volto=I'll be right back; ja vou=I am coming; to indo=I am coming; estou indo=I am coming; voltei=I am back;
to de volta=I am back; cai=I got disconnected; caiu=disconnected; fui abaixo=I got disconnected; estou com lag=I have lag;
to com lag=I have lag; ta lagado=it is lagging; que horas sao=what time is it; quantos anos=how old; como assim=what do you mean;
quer dizer=I mean; e ai=what's up; e voce=and you; e tu=and you; eu tambem=me too; eu tambem nao=me neither; nem eu=me neither;
acho que sim=I think so; acho que nao=I don't think so; claro que sim=of course; claro que nao=of course not; de graca=for free;
de borla=for free; sem problema=no problem; sem problemas=no problem; na boa=no worries; nao tem problema=no problem;
nao faz mal=it is fine; nao importa=it does not matter; tanto faz=whatever; deixa pra la=never mind; esquece=never mind;
nem pensar=no way; de jeito nenhum=no way; ta maluco=are you crazy; ta doido=are you crazy; boa sorte=good luck; bom jogo=good game;
bem jogado=well played; boa=nice one; muito bem=well done; bom trabalho=good job; parabens=congratulations; feliz natal=merry christmas;
feliz ano novo=happy new year; boas festas=happy holidays; te amo=I love you; amo-te=I love you; saudades=I miss you;
me chama=whisper me; chama no privado=whisper me; manda mensagem=send a message; me convida=invite me; convida ai=invite please;
manda convite=send an invite; me ajuda=help me; ajuda-me=help me; me espera=wait for me; espera-me=wait for me; me segue=follow me;
segue-me=follow me; me avisa=let me know; avisa-me=let me know; cala a boca=shut up; cala-te=shut up; vai embora=go away;
anda ca=come here; vem ca=come here; vem aqui=come here; olha so=look; nao sei=I don't know; nao entendi=I did not understand;
nao percebi=I did not understand; nao falo ingles=I do not speak English; fala ingles=do you speak English;
falas ingles=do you speak English; fala portugues=do you speak Portuguese; voce e de onde=where are you from;
de onde voce e=where are you from; de onde es=where are you from; sou de=I am from; sou do=I am from; sou brasileiro=I am Brazilian;
sou portugues=I am Portuguese; qual seu nivel=what level are you; que nivel es=what level are you; quanto custa=how much is it;
quanto e=how much is it; quanto ta=how much is it; ta quanto=how much is it; esta pronto=are you ready $; estas pronto=are you ready $;
todos prontos=everyone ready; estou pronto=I am ready; to pronto=I am ready; to on=I am online; ta on=is online;
]]
-- chat shorthand, written out before translating (both countries; with or without accents)
local SLANG_PT = [[
vc=você; vcs=vocês; ce=você; oce=você; voce=você; q=que; oq=o que; oque=o que; pq=porque; pqe=porque; porq=porque; tb=também; tbm=também;
tmb=também; n=não; ñ=não; nao=não; naum=não; nn=não; s=sim; ss=sim; sss=sim; ssim=sim; eh=é; neh=né; ta=está; tá=está;
tah=está; to=estou; tô=estou; tou=estou; tava=estava; tavas=estavas; tamo=estamos; tamos=estamos; tas=estás;
tás=estás; pra=para; pro=para o; pros=para os; pras=para as; cmg=comigo; ctg=contigo; mt=muito; mto=muito; mta=muita; mts=muitos;
muit=muito; td=tudo; tds=todos; tdo=tudo; hj=hoje; agr=agora; dpois=depois; dp=depois; amanha=amanhã; blz=beleza; vlw=valeu;
vlww=valeu; flw=tchau; falou=tchau; obg=obrigado; obgd=obrigado; brigado=obrigado; brigada=obrigada; obrigadao=obrigado; pfv=por favor;
pf=por favor; pfvr=por favor; plz=por favor; pls=por favor; porfavor=por favor; dnd=de nada; nd=nada; ngm=ninguém; ng=ninguém;
alg=alguém; algm=alguém; alguem=alguém; qnd=quando; qdo=quando; qnt=quanto; qto=quanto; qts=quantos; qm=quem; qq=qualquer; qlqr=qualquer;
aki=aqui; aq=aqui; ae=aí; aew=aí; ai=aí; la=lá; oie=oi; oii=oi; oiii=oi; ola=olá; bd=bom dia; bt=boa tarde; bn=boa noite;
bnoite=boa noite; bdia=bom dia; tmj=estamos juntos; fmz=beleza; jae=beleza; sla=sei lá; seila=sei lá; tlgd=sabe; tendi=entendi;
intendi=entendi; vdd=verdade; ctz=certeza; msm=mesmo; mlk=cara; mano=cara; vei=cara; véi=cara; bro=cara; man=cara; mn=cara;
parca=cara; parça=cara; gajo=cara; pa=cara; pá=cara; puto=cara; miudo=criança; guri=menino; mds=meu deus; pqp=droga; fdp=idiota;
vsf=droga; tnc=droga; crl=droga; krl=droga; carai=droga; caraca=nossa; aff=nossa; affs=nossa; uai=nossa; bah=nossa; rs=haha;
rsrs=haha; rsrsrs=haha; huehue=haha; hue=haha; hehe=haha; hahaha=haha; ahah=haha; ahahah=haha; lol=haha; lmao=haha; xd=haha;
pala=paladino; pally=paladino; sacer=sacerdote; priest=sacerdote; padre=sacerdote; xama=xamã; shaman=xamã; lock=bruxo; wl=bruxo;
dk=cavaleiro da morte; dudu=druida; druid=druida; hunter=caçador; cacador=caçador; rogue=ladino; war=guerreiro; warr=guerreiro;
mage=mago; heal=healer; healler=healer; hiler=healer; curandeiro=curador; tanker=tank; tanque=tank; dd=dps; grp=grupo; pt=grupo;
party=grupo; gld=guilda; guild=guilda; cla=guilda; clã=guilda; dg=masmorra; dgs=masmorras; dungeon=masmorra; inst=masmorra; masmo=masmorra;
hc=heroico; lfg=procuro grupo; lfm=procuro gente; lf=procuro; lf1m=procuro mais 1; lf2m=procuro mais 2;
lf3m=procuro mais 3; wts=vendo; wtb=compro; wtt=troco; inv=convite; invita=convida; invite=convite; pm=mensagem; pv=privado;
pvt=privado; priv=privado; whisp=mensagem; wisp=mensagem; sumon=invocação; summon=invocação; tp=teleporte; lvl=nível; lv=nível;
nv=nível; nvl=nível; level=nível; mats=materiais; mat=material; upando=upando; upar=upar; char=personagem; chars=personagens; pj=personagem; perso=personagem;
boneco=personagem; sv=servidor; server=servidor; rep=reputação; prof=profissão; profs=profissões; ferreiro=ferreiro; joia=joalheiro;
alq=alquimista; engi=engenheiro; mount=montaria; monta=montaria; ress=ressuscitar; rez=ressuscitar; buffs=buffs; mobs=mobs;
g=ouro; gold=ouro; golds=ouro; po=ouro; grana=dinheiro; adc=adiciona; brb=já volto;
bbl=volto depois; gg=bom jogo; wp=bem jogado; gz=parabéns; gratz=parabéns; grats=parabéns; gl=boa sorte; ty=obrigado; thx=obrigado;
np=sem problema; sry=desculpa; sorry=desculpa; foimal=foi mal; dsclp=desculpa; dscp=desculpa; pera=espera; perai=espera aí;
peraí=espera aí; pera ai=espera aí; vamo=vamos; vambora=vamos; bora=vamos; simbora=vamos; partiu=vamos; vms=vamos; fds=fim de semana;
findi=fim de semana; niver=aniversário; bj=beijo; bjs=beijos; abs=abraço; ventobravo=Stormwind; altaforja=Ironforge;
luaprata=Silvermoon; orgri=Orgrimmar; dala=Dalaran; shat=Shattrath; icc=Icecrown Citadel; nax=Naxxramas; naxx=Naxxramas;
]]

------------------------------------------------------------------------
-- the phrasebook itself (the same workings as the Spanish one, with Portuguese grammar)
------------------------------------------------------------------------
local function Build(VAR)      -- VAR: "br" (Brazil) or "pt" (Portugal)
local BR = (VAR ~= "pt")
-- an entry "english=brazil|portugal" gives one list to write with and one more that is only read
local function choose(data)
	local main = data:gsub("=([^;|]*)|([^;]*)", function(x, y) return "=" .. (BR and x or y) end)
	local alt = {}
	for k, x, y in data:gmatch("([^=;]+)=([^;|]*)|([^;]*)") do alt[#alt + 1] = k .. "=" .. (BR and y or x) end
	return main, table.concat(alt, ";") .. ";"
end
local NOUNS, NOUNS2 = choose(NOUNS)
local ADJS, ADJS2 = choose(ADJS)
local VERBS, VERBS2 = choose(VERBS)
local WORDS, WORDS2 = choose(WORDS)
local PHRASES, PHRASES2 = choose(PHRASES)
local PHRASES_EN = choose(PHRASES_EN)
local ES_WORDS, PHRASES_ES, SLANG_ES = PT_WORDS, PHRASES_PT, SLANG_PT
local UP = { ["Á"] = "á", ["É"] = "é", ["Í"] = "í", ["Ó"] = "ó", ["Ú"] = "ú", ["Ü"] = "ü", ["Ã"] = "ã", ["Õ"] = "õ", ["Â"] = "â", ["Ê"] = "ê",
	["Ô"] = "ô", ["À"] = "à", ["Ç"] = "ç", ["Ñ"] = "ñ" }
local PLAIN = { ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ã"] = "a", ["õ"] = "o", ["â"] = "a", ["ê"] = "e",
	["ô"] = "o", ["à"] = "a", ["ç"] = "c", ["ñ"] = "n" }
local function lower(s) return (s:lower():gsub("\195[\128-\191]", UP)) end
local function plain(s) return (s:gsub("\195[\128-\191]", PLAIN)) end
local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
local function each(data, f) for k, v in data:gmatch("([^=;]+)=([^;]*)") do f(trim(k), trim(v)) end end
local function set(list) local t = {} for w in list:gmatch("%S+") do t[w] = true end return t end
local function words(s) local t = {} for w in s:gmatch("%S+") do t[#t + 1] = w end return t end
local function split2(s) local a, b = s:match("^(%S+)(.*)$") return a or s, b or "" end

-- Portuguese word forms
local ODD_PLURAL = { ["mão"] = "mãos", ["irmão"] = "irmãos", ["pão"] = "pães", ["cão"] = "cães", ["alemão"] = "alemães", ["mal"] = "males",
	["qualquer"] = "quaisquer", ["grátis"] = "grátis", ["bem"] = "bem", ["simples"] = "simples", ["ônibus"] = "ônibus", ["deus"] = "deuses",
	["país"] = "países", ["mês"] = "meses", ["inglês"] = "ingleses", ["português"] = "portugueses" }
local function esPlural1(w)
	if ODD_PLURAL[w] then return ODD_PLURAL[w] end
	if not w:find("[%a\128-\255]$") then return w end
	if w:match("ão$") then return w:sub(1, -4) .. "ões" end                       -- missão, missões
	local p = plain(w)
	if p:match("[aeiou]$") then return w .. "s" end
	if w:match("m$") then return w:sub(1, -2) .. "ns" end                          -- item, itens
	if w:match("[aeou]l$") then                                                    -- animal, animais; nível, níveis
		if w:match("el$") and not w:find("\195") then return w:sub(1, -3) .. "éis" end   -- papel, papéis
		return w:sub(1, -2) .. "is"
	end
	if w:match("il$") then return w:find("\195") and (w:sub(1, -3) .. "eis") or (w:sub(1, -2) .. "s") end   -- fácil, fáceis; hostil, hostis
	if w:match("[rz]$") then return w .. "es" end                                  -- jogador, jogadores
	if p:match("s$") then return w end
	return w .. "s"                                                                -- words taken over as they are: tanks, buffs
end
local function esPlural(w) local a, b = split2(w) return esPlural1(a) .. b end
local function esGender(w, mark)
	if mark then return mark end
	local p = plain((split2(w)))
	if p:match("a$") or p:match("as$") or p:match("[cs]ao$") or p:match("dade$") or p:match("gem$") then return "f" end
	return "m"
end
-- good, bad and the like have forms of their own: masculine, feminine, and both again for many
local ODD_ADJ = { bom = { "bom", "boa", "bons", "boas" }, mau = { "mau", "má", "maus", "más" }, ["europeu"] = { "europeu", "europeia", "europeus", "europeias" },
	["só"] = { "só", "só", "sós", "sós" } }
local SAME_F = { melhor = true, pior = true, maior = true, menor = true, superior = true, inferior = true, anterior = true, popular = true }
local function agree(adj, g, n)
	local a, rest = split2(adj)
	if a == "bem" or a == "op" or a == "afk" or a == "online" or a == "offline" or a == "em" or a == "sem" or a == "corpo" or a == "à" then return adj end
	local odd = ODD_ADJ[a]
	if odd then return odd[(g == "f" and 2 or 1) + (n == "p" and 2 or 0)] .. rest end
	if g == "f" then
		if a:match("o$") then a = a:sub(1, -2) .. "a"
		elseif a:match("ês$") then a = a:sub(1, -4) .. "esa"
		elseif a:match("or$") and not SAME_F[a] then a = a .. "a"
		elseif a:match("ão$") then a = a:sub(1, -4) .. "ã" end
	end
	if n == "p" then a = esPlural1(a) end
	return a .. rest
end

-- Spanish verbs
local IRR = {}
for entry in IRREGULAR:gmatch("[^;]+") do
	local inf = trim(entry):match("^([^|]+)|")
	if inf then
		local e = {}
		for k, v in entry:gmatch("|(%a+)=([^|]+)") do
			v = trim(v)
			if v:find(",") then
				local t = {}
				for f in v:gmatch("[^,]+") do t[#t + 1] = f end
				e[k] = t
			else e[k] = v end
		end
		IRR[inf] = e
	end
end
local END = {
	a = { pres = { "o", "as", "a", "amos", "am" }, pret = { "ei", "aste", "ou", "amos", "aram" }, imperf = { "ava", "avas", "ava", "ávamos", "avam" } },
	e = { pres = { "o", "es", "e", "emos", "em" }, pret = { "i", "este", "eu", "emos", "eram" }, imperf = { "ia", "ias", "ia", "íamos", "iam" } },
	i = { pres = { "o", "es", "e", "imos", "em" }, pret = { "i", "iste", "iu", "imos", "iram" }, imperf = { "ia", "ias", "ia", "íamos", "iam" } },
}
local function conj(inf, tense, p)
	local ir = IRR[inf]
	if ir and ir[tense] then return ir[tense][p] end
	local stem, e = inf:match("^(.*)([aei])r$")
	if not stem then return inf end
	if tense == "pret" and p == 1 and e == "a" then                 -- fiquei, paguei, comecei
		if stem:match("ç$") then stem = stem:sub(1, -3) .. "c" elseif stem:match("c$") then stem = stem:sub(1, -2) .. "qu" elseif stem:match("g$") then stem = stem .. "u" end
		return stem .. "ei"
	end
	if tense == "pres" then
		if e == "a" and stem:match("e$") and p ~= 4 then return stem .. "i" .. END.a.pres[p] end      -- bloquear: bloqueio, bloqueia
		if p == 1 and e ~= "a" then
			if stem:match("c$") then return stem:sub(1, -2) .. "ço" end                                 -- conhecer: conheço
			if stem:match("g$") then return stem:sub(1, -2) .. "jo" end                                 -- proteger: protejo
			if stem:match("gu$") then return stem:sub(1, -2) .. "o" end
		end
	end
	return stem .. END[e][tense][p]
end
local function gerund(inf)
	local ir = IRR[inf]
	if ir and ir.ger then return ir.ger end
	local stem, e = inf:match("^(.*)([aei])r$")
	if not stem then return inf end
	return stem .. (e == "a" and "ando" or e == "e" and "endo" or "indo")
end
local function participle(inf)
	local ir = IRR[inf]
	if ir and ir.part then return ir.part end
	local stem, e = inf:match("^(.*)([aei])r$")
	if not stem then return inf end
	return stem .. (e == "a" and "ado" or "ido")
end
local function imperative(inf)
	local ir = IRR[inf]
	if ir and ir.imp then return ir.imp end
	return conj(inf, "pres", 3)
end
-- "don't wait": Brazil says it like the plain order in chat (não espera); Portugal has its own form (não esperes)
local function subj(inf, p)          -- espere, esperes, esperem / faça ...
	local first = conj(inf, "pres", 1)
	local e = inf:match("([aei])r$")
	if not e or not first:match("o$") then return conj(inf, "pres", p) end
	local stem = first:sub(1, -2)
	if e == "a" then
		if stem:match("c$") then stem = stem:sub(1, -2) .. "qu" elseif stem:match("g$") then stem = stem .. "u" elseif stem:match("ç$") then stem = stem:sub(1, -3) .. "c" end
		return stem .. ((p == 2) and "es" or (p == 5) and "em" or "e")
	end
	return stem .. ((p == 2) and "as" or (p == 5) and "am" or "a")
end
local function negImp(inf)
	if BR then return conj(inf, "pres", 3) end
	return subj(inf, 2)
end
local function stressed(word) return word end

-- English verb forms
local EIRR = {}
each(EN_IRREGULAR, function(k, v)
	local t = {}
	for f in (v .. ","):gmatch("([^,]*),") do t[#t + 1] = f end
	EIRR[k] = t
end)
local function en3s(v)
	local a, b = split2(v)
	local ir = EIRR[a]
	if ir and ir[1] and ir[1] ~= "" then return ir[1] .. b end
	if a:match("[sxz]$") or a:match("[cs]h$") or a:match("o$") then a = a .. "es"
	elseif a:match("[^aeiou]y$") then a = a:sub(1, -2) .. "ies"
	else a = a .. "s" end
	return a .. b
end
local function enPast(v)
	local a, b = split2(v)
	local ir = EIRR[a]
	if ir and ir[2] and ir[2] ~= "" then return ir[2] .. b end
	if a:match("e$") then a = a .. "d" elseif a:match("[^aeiou]y$") then a = a:sub(1, -2) .. "ied" else a = a .. "ed" end
	return a .. b
end
local function enPP(v)
	local a, b = split2(v)
	local ir = EIRR[a]
	if ir and ir[4] and ir[4] ~= "" then return ir[4] .. b end
	return enPast(v)
end
local function enIng(v)
	local a, b = split2(v)
	local ir = EIRR[a]
	if ir and ir[3] and ir[3] ~= "" then return ir[3] .. b end
	if a:match("ie$") then a = a:sub(1, -3) .. "ying"
	elseif a:match("[^e]e$") and a ~= "be" then a = a:sub(1, -2) .. "ing"
	else a = a .. "ing" end
	return a .. b
end
local function enPlural(n)
	if n == "man" then return "men" elseif n == "woman" then return "women" elseif n == "people" then return n end
	if n:match("[sxz]$") or n:match("[cs]h$") then return n .. "es" end
	if n:match("[^aeiou]y$") then return n:sub(1, -2) .. "ies" end
	return n .. "s"
end

------------------------------------------------------------------------
-- lookup tables, built once from the lists above
------------------------------------------------------------------------
local PH = { en = {}, es = {} }          -- phrases by their first word
local function addPhrase(lang, key, entry)
	local w = words(key)
	entry.words, entry.n = w, #w
	local list = PH[lang][w[1]]
	if not list then list = {} PH[lang][w[1]] = list end
	for _, e in ipairs(list) do if e.n == entry.n and table.concat(e.words, " ") == key then return end end
	list[#list + 1] = entry
	table.sort(list, function(a, b) return a.n > b.n end)
end

local EN_NOUN, ES_NOUN = {}, {}
local function loadNoun(en, es)
	local mark
	es, mark = es:match("^(.-):([mf])$") or es, es:match(":([mf])$")
	local e = { es = es, g = esGender(es, mark) }
	if en:find(" ") then addPhrase("en", en, { noun = { es = es, g = e.g, n = "s", sing = es } }) else EN_NOUN[en] = EN_NOUN[en] or e end
	local s, p = plain(es), plain(esPlural(es))
	if s:find(" ") then
		addPhrase("es", s, { noun = { en = en, n = "s" } })
		addPhrase("es", p, { noun = { en = en, n = "p" } })
	else
		ES_NOUN[s] = ES_NOUN[s] or { en = en, n = "s" }
		ES_NOUN[p] = ES_NOUN[p] or { en = en, n = "p" }
	end
end
each(NOUNS, loadNoun) each(NOUNS2, loadNoun)
local EN_ADJ, ES_ADJ = {}, {}
local function loadAdj(en, es)
	EN_ADJ[en] = EN_ADJ[en] or es
	for _, g in ipairs({ "m", "f" }) do for _, n in ipairs({ "s", "p" }) do
		local f = plain(agree(es, g, n))
		ES_ADJ[f] = ES_ADJ[f] or en
	end end
end
each(ADJS, loadAdj) each(ADJS2, loadAdj)
local PRE, ESTAR = set(ADJ_PRE), set(ADJ_ESTAR)
local APOC = {}

local EN_VERB, ES_VERB_EN, ES_REFL, ES_REST = {}, {}, {}, {}
local EN_FORM = {}
local function loadVerb(en, es)
	local first, rest = split2(es)
	rest = trim(rest)
	local v = { inf = first }
	if first:match("%-se$") then v.inf = first:sub(1, -4) v.refl = true ES_REFL[v.inf] = true end
	if rest == "a" then v.a = true elseif rest ~= "" then v.rest = rest ES_REST[v.inf] = ES_REST[v.inf] or words(plain(rest)) end
	EN_VERB[en] = EN_VERB[en] or v
	ES_VERB_EN[v.inf] = ES_VERB_EN[v.inf] or en
	EN_FORM[(split2(en))] = { (split2(en)), "base" }
end
each(VERBS, loadVerb) each(VERBS2, loadVerb)
ES_VERB_EN.ser, ES_VERB_EN.estar, ES_VERB_EN.poder, ES_VERB_EN.dever, ES_VERB_EN.haver = "be", "be", "can", "should", "have"
ES_VERB_EN.pegar, ES_VERB_EN.apanhar, ES_VERB_EN.perceber = "get", "get", "understand"
do
	local bases = {}
	for b in pairs(EN_FORM) do bases[#bases + 1] = b end
	for _, b in ipairs(bases) do
		for form, f in pairs({ ["3s"] = en3s, past = enPast, ing = enIng, pp = enPP }) do
			local w = f(b)
			if not EN_FORM[w] then EN_FORM[w] = { b, form } end
		end
	end
end
local FIRST, A_VERB = set(VERB_FIRST), set(VERB_A)
FIRST["for"] = nil
-- "look for tank" is "I am looking for"; "look at this" is an order
local function first(l, fw) return FIRST[fw] and (fw ~= "look" or l == "look for") end
-- verbs that take a whole sentence after them: i think he is afk = creo que está afk
local THAT = set("think believe hope know say see feel guess bet")

local ES_FORM = {}
do
	local function reg(form, a)
		form = plain(form)
		local l = ES_FORM[form]
		if not l then l = {} ES_FORM[form] = l end
		l[#l + 1] = a
	end
	for inf in pairs(ES_VERB_EN) do
		for _, tense in ipairs({ "pres", "pret", "imperf" }) do
			for p = 1, 5 do reg(conj(inf, tense, p), { inf = inf, mode = tense, p = p }) end
		end
		reg(inf, { inf = inf, mode = "inf" })
		for _, x in ipairs({ "es", "mos", "em" }) do reg(inf .. x, { inf = inf, mode = "inf" }) end     -- por esperares, para irmos
		reg(gerund(inf), { inf = inf, mode = "ger" })
		reg(participle(inf), { inf = inf, mode = "part" })
		reg(imperative(inf), { inf = inf, mode = "imp" })
		reg(subj(inf, 3), { inf = inf, mode = "imp" })       -- espere, esperes, esperem: orders
		reg(subj(inf, 2), { inf = inf, mode = "imp" })
		reg(subj(inf, 5), { inf = inf, mode = "imp" })
	end
end

local EN_WORD, ES_WORD = {}, {}
each(ES_WORDS, function(es, en)
	es = plain(es)
	if es:find(" ") then addPhrase("es", es, { val = en }) else ES_WORD[es] = ES_WORD[es] or en end
end)
local function loadWord(en, es)
	EN_WORD[en] = EN_WORD[en] or es
	local p = plain(es)
	if p:find(" ") then addPhrase("es", p, { val = en }) else ES_WORD[p] = ES_WORD[p] or en end
end
each(WORDS, loadWord) each(WORDS2, loadWord)
each(PHRASES_EN, function(en, es)
	local kind, whole
	if es:match(">$") then kind = "verb" es = trim(es:sub(1, -2)) end
	if es:match("%$$") then whole = true es = trim(es:sub(1, -2)) end          -- "$": only when it is the whole line
	addPhrase("en", en, { val = es, kind = kind, whole = whole })
end)
each(PHRASES_ES, function(es, en)
	local whole = en:match("%$$") and true or nil          -- "$": only when it is the whole line
	local first = en:match("%^$") and true or nil          -- "^": only at the start of the line
	if whole or first then en = trim(en:sub(1, -2)) end
	addPhrase("es", plain(es), { val = en, whole = whole, first = first })
end)
local function loadPhrase(en, es)
	local kind
	if es:match(">$") then kind = "verb" es = trim(es:sub(1, -2)) end
	addPhrase("en", en, { val = es, kind = kind })
	addPhrase("es", plain(es), { val = en, kind = kind })
end
each(PHRASES, loadPhrase) each(PHRASES2, loadPhrase)
local CONTR = {}
each(CONTRACT, function(k, v) CONTR[k] = v end)
local SLANG = { en = {}, es = {} }
each(SLANG_EN, function(k, v) if not k:find(" ") then SLANG.en[k] = v end end)
each(SLANG_ES, function(k, v) k = plain(k) if not k:find(" ") and not ES_NOUN[k] then SLANG.es[k] = v end end)

-- word sets for telling the two languages apart
local EN_ANY, ES_ANY = {}, {}
for _, t in ipairs({ EN_NOUN, EN_ADJ, EN_FORM, EN_WORD, CONTR, SLANG.en }) do for k in pairs(t) do EN_ANY[k] = true end end
for _, t in ipairs({ ES_NOUN, ES_ADJ, ES_FORM, ES_WORD, SLANG.es }) do for k in pairs(t) do ES_ANY[k] = true end end
for lang, any in pairs({ en = EN_ANY, es = ES_ANY }) do
	for _, list in pairs(PH[lang]) do for _, e in ipairs(list) do for _, w in ipairs(e.words) do any[w] = true end end end
end
for _, w in ipairs({ "eu", "tu", "voce", "voces", "ele", "ela", "eles", "elas", "o", "os", "as", "um", "uma", "me", "te", "se", "lhe", "sao", "nao", "com", "sem", "em", "no", "na", "do", "da", "dos", "das", "ao", "tem", "sou", "foi", "e" }) do ES_ANY[w] = true end

------------------------------------------------------------------------
-- splitting a line into words (short forms and slang written out, known phrases joined)
------------------------------------------------------------------------
local IS_INF = {}
for inf in pairs(ES_VERB_EN) do IS_INF[plain(inf)] = true end
local function prepare(text, lang)
	local keep = {}
	text = text:gsub("%b[]", function(s) keep[#keep + 1] = s return " \1" .. #keep .. "\1 " end)   -- [links] stay as they are
	text = text:gsub("¿", " "):gsub("¡", " ")
	local T = {}
	local function push(raw, depth)
		local pre, core, post = raw:match("^(%p*)(.-)(%p*)$")
		if core == "" then T[#T + 1] = { fix = raw, pre = "", post = "" } return end
		local w = lower(core)
		local key = (lang == "es") and plain(w) or w
		local exp = (depth == 0 and SLANG[lang][key]) or (lang == "en" and depth < 2 and CONTR[key])
		if lang == "es" and depth == 0 and (key:match("^kk+$") or key:match("^rsrs[rs]*$") or key:match("^hue[hue]*$")) then exp = "haha" end   -- kkkkk
		if exp then
			local parts = words(exp)
			local from = #T + 1
			for _, p in ipairs(parts) do push(p, depth + 1) end
			if T[from] then T[from].pre = pre .. T[from].pre T[#T].post = T[#T].post .. post end
			return
		end
		T[#T + 1] = { o = core, w = key, x = w, pre = pre, post = post }
	end
	for raw in text:gmatch("%S+") do
		local k = raw:match("^\1(%d+)\1$")
		if k then T[#T + 1] = { fix = keep[tonumber(k)], kind = "noun", pre = "", post = "" } else push(raw, 0) end
	end
	local R, i = {}, 1
	while i <= #T do
		local t, hit = T[i], nil
		local list = not t.fix and PH[lang][t.w]
		if list then
			for _, ph in ipairs(list) do
				local ok = i + ph.n - 1 <= #T
				if ok then
					for k = 2, ph.n do
						local u = T[i + k - 1]
						if u.fix or u.w ~= ph.words[k] or T[i + k - 2].post ~= "" then ok = false break end
					end
				end
				-- ("vamos" by itself is "let us go"; "vamos a morir" is the verb: we are going to ...)
				if ok and lang == "es" and ph.n == 1 and t.w == "vamos" and T[i + 1] and t.post == "" and T[i + 1].w and IS_INF[T[i + 1].w] then ok = false end
				if ok and ph.whole and not (i == 1 and ph.n == #T) then ok = false end
				if ok and ph.first and i ~= 1 then ok = false end
				if ok then hit = ph break end
			end
		end
		if hit then
			R[#R + 1] = { fix = hit.val, noun = hit.noun, kind = hit.kind, pre = t.pre, post = T[i + hit.n - 1].post }
			i = i + hit.n
		else R[#R + 1] = t i = i + 1 end
	end
	return R
end
------------------------------------------------------------------------
-- English -> Spanish
------------------------------------------------------------------------
-- Brazil: "you" is você, with the forms of he / she; Portugal: tu, with its own
local SUBJ = { i = 1, you = BR and 3 or 2, he = 3, she = 3, it = 3, we = 4, they = 5 }
local SUBJ_SHOW = { he = "ele", she = "ela", they = "eles", you = BR and "você" or nil }
local PRON_ALONE = { i = "eu", you = BR and "você" or "tu", he = "ele", she = "ela", it = "isso", we = "nós", they = "eles" }
local OBJ = { me = "me", you = "te", him = "ele", her = "ela", it = "isso", us = "nos", them = "eles" }
local IOBJ = { me = "me", you = "te", him = "lhe", her = "lhe", us = "nos", them = "lhes" }
local OBJ_PREP = { me = "mim", you = BR and "você" or "ti", him = "ele", her = "ela", it = "isso", us = "nós", them = "eles" }
local REFL = { "me", BR and "se" or "te", "se", "nos", "se" }
-- him, her, it, them: Brazil says them after the verb as they are (mata ele); Portugal hangs -o, -a on the verb (mata-o)
local THIRD = { ele = "o", ela = "a", isso = "o", eles = "os" }
local WITH_PREP = { de = true, em = true, com = true, para = true }
local PULL = { nunca = true, ["já"] = true, ["também"] = true, ["só"] = true, quase = true, ainda = true, sempre = true, que = true, quem = true,
	onde = true, quando = true, como = true, porque = true, se = true, ["ninguém"] = true, ["alguém"] = true, tudo = true, todos = true }
local AFTER_PREP = { me = "mim", te = BR and "você" or "ti", nos = "nós" }
local function hang(form, x)
	if form:match("[rsz]$") then                                  -- matar + o = matá-lo
		local stem, e = form:match("^(.*)([aei])r$")
		if stem then return stem .. ((e == "a") and "á" or (e == "e") and "ê" or "i") .. "-l" .. x end
		return form:sub(1, -2) .. "-l" .. x
	end
	if form:match("m$") or form:match("ão$") or form:match("õe$") then return form .. "-n" .. x end
	return form .. "-" .. x
end
local BE = { am = { "pres", 1 }, is = { "pres", 3 }, are = { "pres" }, was = { "imperf" }, were = { "imperf" }, be = { "inf" } }
local MODAL = { can = { "poder", "pres" }, could = { "poder", "cond" }, should = { "dever", "pres" }, must = { "dever", "pres" }, may = { "poder", "pres" }, might = { "poder", "cond" } }
local COND = { poder = { "poderia", "poderias", "poderia", "poderíamos", "poderiam" } }
local SU = BR and { "seu", "sua", "seus", "suas" } or { "o seu", "a sua", "os seus", "as suas" }
local ALGUN = { "algum", "alguma", "alguns", "algumas" }
local OTRO = { "outro", "outra", "outros", "outras" }
local ESSE = { "esse", "essa", "esses", "essas" }
local ESTE, ESE = BR and ESSE or { "este", "esta", "estes", "estas" }, ESSE
local DET = {   -- masculine, feminine, masculine plural, feminine plural. Portugal puts "o", "a" before my, your, our
	the = { "o", "a", "os", "as" }, a = { "um", "uma", "uns", "umas" }, an = { "um", "uma", "uns", "umas" },
	my = BR and { "meu", "minha", "meus", "minhas" } or { "o meu", "a minha", "os meus", "as minhas" },
	your = BR and { "seu", "sua", "seus", "suas" } or { "o teu", "a tua", "os teus", "as tuas" }, his = SU, her = SU, its = SU, their = SU,
	our = BR and { "nosso", "nossa", "nossos", "nossas" } or { "o nosso", "a nossa", "os nossos", "as nossas" },
	this = ESTE, these = ESTE, that = ESE, those = ESE,
	some = ALGUN, any = ALGUN, other = OTRO, another = OTRO, many = { "muitos", "muitas", "muitos", "muitas" },
	no = { "nenhum", "nenhuma", "nenhum", "nenhuma" }, all = { "todo o", "toda a", "todos os", "todas as" },
}
local DET_ALONE = { the = "o", a = "um", an = "um", my = "meu", your = BR and "seu" or "teu", his = "dele", her = "dela", its = "seu", their = "deles",
	our = "nosso", this = BR and "isso" or "isto", these = BR and "esses" or "estes", that = "isso", those = "esses", some = "alguns", any = "algum",
	other = "outro", another = "outro", many = "muitos" }
local PREP = set("with without for from of in on at by about near inside outside behind after before until between against during")
local CONJ = set("and or but because if when while then so that than")
local LOC = set("in at on near inside outside behind here there with")
local EL_FEM = {}
local INDEF = set("anyone anybody someone somebody everyone everybody nobody who")
local ROLE = set("tank healer dps tanque sanador curador")
local MIDADV = set("almost just already never always usually really also still only even sometimes often probably actually")
local TIMEW = set("second seconds minute minutes hour hours day days week weeks month months year years while moment bit")
local NUMW = set("a an one two three four five six seven eight nine ten few couple some")
-- verbs followed by an -ing form: the Portuguese verb, the word between, and the form of what follows
local ING_AFTER = { stop = { "stop", "de", "inf" }, quit = { "stop", "de", "inf" }, keep = { "continue", nil, "ger" }, continue = { "continue", nil, "ger" },
	start = { "start", "a", "inf" }, begin = { "start", "a", "inf" }, finish = { "finish", "de", "inf" } }
-- people who are "-a" when a woman is meant (she is my friend = ela é minha amiga)
local WOMAN = set("amigo inimigo jogador vendedor instrutor treinador mago guerreiro cacador bruxo novato veterano filho namorado vizinho desconhecido menino primo tio professor medico curador lider")

local function nounOf(w)
	if not w then return end
	local e = EN_NOUN[w]
	if e then return { es = e.es, g = e.g, n = "s", sing = e.es } end
	local s = w:match("^(.+)ies$")
	e = s and EN_NOUN[s .. "y"]
	if not e then s = w:match("^(.+)es$") e = s and EN_NOUN[s] end
	if not e then s = w:match("^(.+)s$") e = s and EN_NOUN[s] end
	if e then
		local many = esPlural(e.es)
		-- a word taken over from English as it is: adds, buffs, healers, bosses (portal, item, tutorial keep the Portuguese way)
		if e.es == s and not e.es:find("[aeioulmz]$") and not e.es:find("[ao]r$") then many = e.es .. (e.es:find("ss$") and "es" or "s") end
		return { es = many, g = e.g, n = "p", sing = e.es }
	end
end

local function EnEs(text)
	local T = prepare(text, "en")
	local n, out, unknown = #T, {}, 0
	local subj, sG, sN          -- who the sentence is about, and gender / number for words after "to be"
	local she = false           -- the sentence is about "she": what she is said to be is in the feminine
	local prev, lastN, lastG, lastWord, progressive = "start", nil, nil, nil, false
	local before                 -- what came before "prev"
	local rel                    -- where the "que" of "the addon (that) i ..." stands in the output
	local whereQ = false         -- "where" has been said: what follows "is" is a place (estar)
	local function W(j) local t = T[j] if t and not t.fix and not t.noun then return t.w end end
	local function glued(j) return T[j] and T[j].post == "" end
	local function emit(s) if s and s ~= "" then out[#out + 1] = s end end
	local function nounAt(j) local t = T[j] if not t then return end return t.noun or nounOf(W(j)) end
	local function verbAt(j)
		local w = W(j)
		local f = w and EN_FORM[w]
		if not f then return end
		local nx = W(j + 1)
		if nx and glued(j) and EN_VERB[f[1] .. " " .. nx] then return f[1] .. " " .. nx, f[2], j + 2 end
		if EN_VERB[f[1]] then return f[1], f[2], j + 1 end
	end
	local function isAux(w) return w and (BE[w] or MODAL[w] or w == "will" or w == "do" or w == "does" or w == "did") end
	local function takeObj(k)
		local w = W(k)
		if w and OBJ[w] and glued(k - 1) then
			local nx = W(k + 1)
			if nx and glued(k) then
				if w == "her" and (nounAt(k + 1) or EN_ADJ[nx]) then return nil, k end
				if isAux(nx) then return nil, k end
				if (w == "you" or w == "it") and verbAt(k + 1) and not nounAt(k + 1) then return nil, k end
			end
			return OBJ[w], k + 1
		end
		return nil, k
	end
	local function build(v, mode, p, neg, obj, lead)
		local pro, thing = {}, nil              -- me / te / nos / se, and him / her / it / them
		if v.refl then pro[#pro + 1] = REFL[p or 3] end
		local after                               -- gostar de, precisar de: "of you", "of that" comes behind (gosto de você)
		for _, o in ipairs(type(obj) == "table" and obj or { obj }) do
			if v.rest and WITH_PREP[v.rest] then after = AFTER_PREP[o] or o
			elseif THIRD[o] then thing = o else pro[#pro + 1] = o end
		end
		local form
		if mode == "ger" then form = BR and gerund(v.inf) or ("a " .. v.inf)          -- fazendo / a fazer
		elseif mode == "inf" or lead then form = v.inf
		elseif mode == "imp" then form = neg and negImp(v.inf) or imperative(v.inf)
		else form = conj(v.inf, mode, p) end
		local no = neg and "não " or ""
		local cl = table.concat(pro, " ")
		local s
		if BR then                               -- always in front of its verb: me ajuda, vou te ajudar
			s = (cl ~= "" and (cl .. " ") or "") .. form
			if thing then s = s .. " " .. thing end
			s = no .. (lead and (lead .. " ") or "") .. s
		else                                     -- Portugal: behind with a hyphen (ajuda-me), in front after "não"
			-- (words like nunca, já, só, que, quem pull the pronoun in front too: nunca o fiz, só me segue)
			local front = (neg or PULL[(out[#out] or ""):gsub("%p", "")]) and not lead
			if thing and #pro == 0 and not front then form = hang(form, THIRD[thing]) thing = nil end
			if front then
				s = no .. (cl ~= "" and (cl .. " ") or "") .. (thing and #pro == 0 and (THIRD[thing] .. " ") or "") .. form
				if thing and #pro == 0 then thing = nil end
			else
				s = no .. (lead and (lead .. " ") or "") .. form .. (cl ~= "" and ("-" .. table.concat(pro, "-")) or "")
			end
			if thing then s = s .. " " .. thing end
		end
		if v.rest then s = s .. " " .. v.rest end
		if after then s = s .. " " .. after end
		return s
	end

	local function verbGroup(i)
		local w = W(i)
		local j, p, neg = i, subj, false
		local aux, tense, modal, be
		local demo                      -- "does this sound": the "this", said after the verb
		local perfAdv = false           -- "have never done": the adverb is still to come
		-- "the addon i am working on": the small word left at the end goes in front of "que"
		local function strand(s, v, obj, k)
			if rel and v.rest and not obj and (not T[k] or not glued(k - 1)) and s:sub(-#v.rest - 1) == " " .. v.rest then
				out[rel] = v.rest .. " que"
				s = s:sub(1, -#v.rest - 2)
			end
			return s
		end
		if w == "do" or w == "does" or w == "did" then
			local k = i + 1
			if SUBJ[W(k) or ""] or INDEF[W(k) or ""] or W(k) == "this" or W(k) == "that" then k = k + 1 end
			if W(k) == "not" then k = k + 1 end
			if verbAt(k) then
				aux, tense, j = "do", (w == "did") and "pret" or "pres", i + 1
				if w == "does" and not p then p = 3 end
			end
		elseif (w == "have" or w == "has") and glued(i) then        -- have you seen, i have played: said as "did"
			local k = i + 1
			if SUBJ[W(k) or ""] then k = k + 1 end
			if W(k) == "not" then k = k + 1 end
			if W(k) == "already" or W(k) == "ever" or W(k) == "never" or W(k) == "just" then k = k + 1 end
			local l2, f2 = verbAt(k)
			if l2 and f2 == "pp" or (l2 and f2 == "past" and k > i + 1 and SUBJ[W(i + 1) or ""]) or (l2 and f2 == "past" and EN_FORM[W(k)] and not nounAt(k)) then
				aux, tense, j = "do", "pret", i + 1
				if w == "has" and not p then p = 3 end
				perfAdv = true
			end
		elseif w == "will" then aux, j = "will", i + 1
		elseif MODAL[w] then aux, modal, j = "modal", MODAL[w], i + 1
		elseif BE[w] then aux, be, j = "be", BE[w], i + 1 end
		if aux and SUBJ[W(j) or ""] then   -- "can you", "are you"
			if W(j) == "she" then she = true end
			if SUBJ_SHOW[W(j)] then emit(SUBJ_SHOW[W(j)]) end
			p = SUBJ[W(j)] subj = p j = j + 1
		elseif aux and aux ~= "be" and INDEF[W(j) or ""] and glued(j) then emit(EN_WORD[W(j)]) p = 3 j = j + 1   -- "can someone"
		elseif aux == "do" and (W(j) == "this" or W(j) == "that") and glued(j) and verbAt(j + 1) then demo = DET_ALONE[W(j)] p = 3 j = j + 1 end
		if aux and W(j) == "not" then neg = true j = j + 1 end
		if aux == "will" and W(j) == "be" then emit((neg and "não " or "") .. conj("ir", "pres", p or 3)) return j, "verb" end      -- you will be fine = vai estar bem
		if perfAdv and (W(j) == "already" or W(j) == "ever" or W(j) == "never" or W(j) == "just") then
			if W(j) ~= "just" then emit(EN_WORD[W(j)] == EN_WORD.ever and EN_WORD.already or EN_WORD[W(j)]) end
			j = j + 1
		end

		if be and not p and (W(j) == "this" or W(j) == "that") and glued(j) and T[j + 1] and prev == "start" then   -- is this your first time
			emit(DET_ALONE[W(j)])
			p, j = 3, j + 1
		end
		if be then
			local bp = p or be[2] or ((prev == "noun") and (lastN == "p" and 5 or 3)) or ((w == "are" or w == "were") and 5) or 3
			if p then sG, sN = "m", (bp >= 4) and "p" or "s" elseif prev == "noun" then sG, sN = lastG, lastN else sG, sN = "m", (bp >= 4) and "p" or "s" end
			local tns = be[1]
			local l, f, k = verbAt(j)
			-- "are you coming", "i am going": Spanish says it plainly (vienes, voy), unless it is "going to do"
			if l and f == "ing" and tns ~= "inf" and (l == "come" or (l == "go" and not (W(k) == "to" and glued(k) and verbAt(k + 1)))) then
				emit(build(EN_VERB[l], tns, bp, neg))
				return k, "verb"
			end
			if l and f == "ing" and tns ~= "inf" then
				if l == "go" and W(k) == "to" and glued(k) and verbAt(k + 1) then      -- going to ...
					local l2, _, k2 = verbAt(k + 1)
					local obj
					obj, k2 = takeObj(k2)
					emit(build(EN_VERB[l2], "inf", bp, neg, obj, conj("ir", tns, bp)))
					return k2, "verb"
				end
				local obj
				obj, k = takeObj(k)
				local v = EN_VERB[l]
				local s = build(v, "ger", bp, neg, obj, conj("estar", tns, bp))
				if v.a and not obj and T[k] and glued(k - 1) then s = s .. " a" end
				emit(strand(s, v, obj, k))
				return k, "verb"
			end
			local nx, jj = W(j), j
			if prev ~= "noun" and not p then   -- "is anyone here", "is the tank ready": look past the subject
				while nx and glued(jj) and (DET[nx] or INDEF[nx] or (nounOf(nx) and not ESTAR[nx])) do jj = jj + 1 nx = W(jj) end
				if jj > j and nx and (EN_FORM[nx] or {})[2] == "ing" and tns ~= "inf" then   -- "is your addon working"
					emit((neg and "não " or "") .. conj("estar", tns, bp))
					progressive = true
					return j, "cop"
				end
			end
			local cop = ((nx and (ESTAR[nx] or LOC[nx])) or lastWord == "where" or whereQ) and "estar" or "ser"
			if tns == "inf" then emit(cop) else emit((neg and "não " or "") .. conj(cop, tns, bp)) end
			return j, "cop"
		end

		local function modalForm(pp) return (modal[2] == "cond") and COND[modal[1]][pp] or conj(modal[1], "pres", pp) end
		local l, f, k = verbAt(j)
		if not l then
			if aux == "modal" then emit((neg and "não " or "") .. modalForm(p or 1)) return j, "verb" end
			if aux == "will" then return j, prev end
			return nil
		end
		local v, fw = EN_VERB[l], (split2(l))
		local mode, person, lead = nil, p, nil
		if aux == "modal" then lead, mode = modalForm(p or 1), "inf"
		elseif aux == "will" then lead, mode = conj("ir", "pres", p or 1), "inf"
		elseif aux == "do" then
			if p then mode = tense elseif first(l, fw) or not neg then mode, person = tense, 1 else mode = "imp" end
		else
			if f == "past" or f == "pp" then mode = "pret"
			elseif f == "ing" and progressive then mode, progressive = "ger", false
			elseif f == "ing" and prev == "start" and not person and not first(l, fw) then      -- "testing my addon" = I am testing
				lead, mode, person = conj("estar", "pres", 1), "ger", 1
			elseif f == "ing" then
				if prev == "prep" then mode = "inf" elseif prev == "verb" or prev == "cop" then mode = "ger" else mode = "pres" end
			elseif prev == "verb" or prev == "prep" or prev == "to" then mode = "inf"
			else mode = "pres" end
			if (mode == "pres" or mode == "pret") and not person then
				if f == "3s" then person = 3
				elseif prev == "noun" then person = (lastN == "p") and 5 or 3
				elseif mode == "pret" or f == "ing" or first(l, fw) then person = 1
				else mode = "imp" end
			end
		end
		local s, obj
		-- stop attacking = deja de atacar; keep going = sigue yendo; start pulling = empieza a pulear
		local chain = ING_AFTER[fw]
		local l3, f3, k3
		if chain and glued(k - 1) then l3, f3, k3 = verbAt(k) end
		if chain and l3 and f3 == "ing" then
			local v2 = EN_VERB[l3]
			obj, k3 = takeObj(k3)
			s = build(EN_VERB[chain[1]], mode, (mode == "imp") and 2 or person, neg, nil, lead) .. (chain[2] and (" " .. chain[2]) or "") .. " "
				.. build(v2, chain[3], person or 3, false, obj)
			if v2.a and not obj and T[k3] and glued(k3 - 1) then s = s .. " a" end
			emit(s)
			return k3, "verb"
		end
		-- "has no mana" = no tiene maná: the "no" goes to the verb
		if not neg and mode ~= "imp" and W(k) == "no" and glued(k - 1) and glued(k) and nounAt(k + 1) then neg = true k = k + 1
		elseif not neg and mode ~= "imp" and T[k] and (T[k].fix == "sei lá" or T[k].fix == "não faço ideia") and glued(k - 1) then neg = true T[k].fix = "ideia" end
		if W(k) == "to" and glued(k - 1) and glued(k) and verbAt(k + 1) and mode ~= "inf" then   -- want to go, have to go
			local l2, _, k2 = verbAt(k + 1)
			local v2 = EN_VERB[l2]
			obj, k2 = takeObj(k2)
			local first = build(v, mode, person, neg, nil, lead)
			if v.inf == "precisar" then first = first:gsub(" de$", "") end                 -- preciso ir
			s = first .. ((v.inf == "ter") and (BR and " que " or " de ") or A_VERB[v.inf] and " a " or (v.inf == "esquecer" or v.inf == "lembrar") and " de " or " ")
				.. build(v2, "inf", person or 3, false, obj)
			k, v = k2, v2
		else
			obj, k = takeObj(k)
			-- give it to me = dámelo: both pronouns go on the verb, the person first; "le lo" is said "se lo"
			local to = obj and W(k) == "to" and glued(k - 1) and glued(k) and W(k + 1)
			if to and IOBJ[to] and not (glued(k + 1) and (nounAt(k + 2) or verbAt(k + 2))) then
				obj = { IOBJ[to], obj }
				k = k + 2
			end
			s = build(v, mode, (mode == "imp") and 2 or person, neg, obj, lead)
		end
		if v.a and not obj and T[k] and glued(k - 1) then s = s .. " a" end
		-- i think it is bugged = pienso que ...
		if THAT[fw] and glued(k - 1) and SUBJ[W(k) or ""] and glued(k) and (isAux(W(k + 1)) or verbAt(k + 1)) then s = s .. " que" end
		emit(strand(s, v, obj, k))
		emit(demo)
		return k, "verb"
	end

	local function nounPhrase(i)
		local j, det, adjs, nouns = i, nil, {}, {}
		local w = W(j)
		if w and DET[w] then det = w j = j + 1 end
		while T[j] and (j == i or glued(j - 1)) do
			local ww = W(j)
			local nn = nounAt(j)
			if #nouns == 0 and ww and EN_ADJ[ww] then adjs[#adjs + 1] = ww
			elseif nn and (#nouns == 0 or T[j].noun or not verbAt(j) or ((prev == "cop" or prev == "det") and ROLE[ww or ""])) then nouns[#nouns + 1] = nn
			else break end
			j = j + 1
		end
		local parts = {}
		if #nouns == 0 then
			local g, nb = "m", "s"
			if prev == "cop" then g, nb = sG or "m", sN or "s" end
			if det then parts[1] = (#adjs > 0) and DET[det][1] or DET_ALONE[det] or det end
			for _, a in ipairs(adjs) do parts[#parts + 1] = agree(EN_ADJ[a], g, nb) end
			emit(table.concat(parts, " "))
			return j, (#adjs > 0) and "adj" or "det"
		end
		local head = nouns[#nouns]
		if she and prev == "cop" and head.g == "m" and WOMAN[plain(head.sing)] then
			local function fem(w) if w:match("or$") then return w .. "a" elseif w:match("ores$") then return w:sub(1, -3) .. "as" end return (w:gsub("o(s?)$", "a%1"):gsub("e(s?)$", "a%1")) end
			head = { es = fem(head.es), sing = fem(head.sing), g = "f", n = head.n }
		end
		local idx = (head.g == "f" and 2 or 1) + (head.n == "p" and 2 or 0)
		if det then
			local d = DET[det][idx]
			if head.n == "s" and EL_FEM[plain(head.es)] and (d == "la" or d == "una") then d = (d == "la") and "el" or "un" end
			parts[1] = d
		end
		local post = {}
		for _, a in ipairs(adjs) do
			local es = EN_ADJ[a]
			if PRE[a] and es ~= "ruim" then
				if head.g == "m" and head.n == "s" then es = APOC[es] or es end
				parts[#parts + 1] = agree(es, head.g, head.n)
			else post[#post + 1] = agree(es, head.g, head.n) end
		end
		local h = head.es
		if #nouns == 2 and ROLE[plain(head.sing)] then h = nouns[1].sing .. " " .. head.es      -- paladin tank: the class first, as players say it
		else for k = #nouns - 1, 1, -1 do h = h .. " de " .. nouns[k].sing end end
		parts[#parts + 1] = h
		for _, a in ipairs(post) do parts[#parts + 1] = a end
		emit(table.concat(parts, " "))
		lastN, lastG = head.n, head.g
		return j, "noun"
	end

	local i = 1
	while i <= n do
		local t, mark = T[i], #out
		local w = W(i)
		local nexti, kind
		if t.noun then nexti, kind = nounPhrase(i)
		elseif t.fix then
			emit(t.fix) nexti, kind = i + 1, t.kind or "word"
			if kind == "verb" then kind = "to" end       -- vamos + what to do
			if t.fix:find(" por$") or t.fix:find(" de$") or t.fix:find(" para$") or t.fix:find(" em$") or t.fix:find(" sem$") then kind = "prep" end
		elseif SUBJ[w] and glued(i) and (isAux(W(i + 1)) or W(i + 1) == "not" or verbAt(i + 1) or (MIDADV[W(i + 1) or ""] and glued(i + 1) and (verbAt(i + 2) or isAux(W(i + 2))))) then
			subj = SUBJ[w]
			she = (w == "she")
			if prev == "noun" then emit("que") rel = #out end       -- the addon (that) i am working on
			emit(SUBJ_SHOW[w])
			nexti, kind = i + 1, "subj"
		elseif w == "more" and i > 1 and glued(i) and glued(i - 1) and nounAt(i + 1) and ((W(i - 1) or ""):match("^%d") or EN_WORD[W(i - 1) or ""] and (W(i - 1) == "one" or W(i - 1) == "two" or W(i - 1) == "three" or W(i - 1) == "four" or W(i - 1) == "five")) then
			table.insert(out, mark, "mais")    -- 2 more players = mais 2 jogadores
			nexti, kind = nounPhrase(i + 1)
			if out[mark + 1] == "um" and lastG == "f" then out[mark + 1] = "uma" end
			if out[mark + 1] == "dois" and lastG == "f" then out[mark + 1] = "duas" end
		elseif (w == "that" or w == "this") and (prev == "start" or prev == "conj") and glued(i) and verbAt(i + 1) and not nounAt(i + 1) then
			emit(DET_ALONE[w])            -- that helped a lot
			subj = 3
			nexti, kind = i + 1, "subj"
		elseif w == "to" and glued(i) and verbAt(i + 1) then
			if prev ~= "verb" then emit("para") end
			nexti, kind = i + 1, "to"
		else
			local vl = verbAt(i)
			local nn = nounOf(w) or EN_ADJ[w]
			local asVerb = (isAux(w) or vl) and w ~= "thanks"
			if vl and nn and not isAux(w) then
				if prev == "to" then asVerb = true
				elseif prev == "det" or prev == "adj" or prev == "prep" or prev == "verb" or prev == "cop" then asVerb = false
				elseif prev == "conj" and before == "noun" then asVerb = false          -- healer and tank
				elseif prev ~= "noun" and prev ~= "subj" and glued(i) and isAux(W(i + 1)) then asVerb = false end
			end
			if asVerb then nexti, kind = verbGroup(i) end
			if not nexti then
				if (w == "ok" or w == "okay") and prev ~= "cop" then emit("ok")
				elseif w == "sure" and prev == "start" and (t.post ~= "" or i == n) then emit("claro")
				elseif DET[w] and glued(i) and (nounAt(i + 1) or EN_ADJ[W(i + 1) or ""]) then nexti, kind = nounPhrase(i)
				elseif nn then nexti, kind = nounPhrase(i)
				elseif w == "that" and prev == "verb" and not (SUBJ[W(i + 1) or ""] or nounAt(i + 1) or verbAt(i + 1)) then emit(DET_ALONE.that)
				elseif OBJ_PREP[w] and prev == "prep" then emit(OBJ_PREP[w])
				elseif PRON_ALONE[w] then emit(PRON_ALONE[w])
				elseif OBJ[w] then emit(OBJ_PREP[w])
				else
					local es = EN_WORD[w] or DET_ALONE[w]
					if w == "for" and (W(i + 1) or ""):match("^%d") then es = "por" end   -- for 50g
					if w == "for" and NUMW[W(i + 1) or ""] and TIMEW[W(i + 2) or ""] then es = "por" end   -- for two years
					if w == "where" then whereQ = true end
					if (w == "before" or w == "after") and (i == n or t.post ~= "") then es = es:gsub(" de$", "") end
					if w == "too" and glued(i) and T[i + 1] and (EN_ADJ[W(i + 1) or ""] or EN_WORD[W(i + 1) or ""]) then es = BR and "muito" or "demasiado" end
					if w == "what" and glued(i) and nounAt(i + 1) then es = "que" end          -- what level = que nível
					if not es and w:find("%a") and not w:find("%d") then unknown = unknown + 1 end
					emit(es or t.o)
					kind = PREP[w] and "prep" or CONJ[w] and "conj" or "word"
					if INDEF[w] then kind, lastN, lastG = "noun", "s", "m" end   -- anyone selling = alguien vende
				end
			end
		end
		nexti = nexti or (i + 1)
		local last = T[nexti - 1]
		if #out > mark then
			out[mark + 1] = t.pre .. out[mark + 1]
			out[#out] = out[#out] .. last.post
		elseif last.post ~= "" and #out > 0 then out[#out] = out[#out] .. last.post end
		before = prev
		prev = kind or "word"
		lastWord = W(nexti - 1)
		if last.post:find("[%.,!%?;:]") then subj, prev, lastN, she, rel, whereQ = nil, "start", nil, false, nil, false end
		i = nexti
	end
	local s = " " .. table.concat(out, " ") .. " "
	-- small words that melt together: de + o = do, em + a = na, a + o = ao, por + o = pelo ...
	for _ = 1, 2 do
		s = s:gsub(" de ([oa]s?) ", " d%1 "):gsub(" em ([oa]s?) ", " n%1 "):gsub(" por ([oa]s?) ", " pel%1 ")
		s = s:gsub(" a o(s?) ", " ao%1 "):gsub(" a a(s?) ", " à%1 ")
		s = s:gsub(" de (ess[ea]s?) ", " d%1 "):gsub(" de (est[ea]s?) ", " d%1 "):gsub(" em (ess[ea]s?) ", " n%1 "):gsub(" em (est[ea]s?) ", " n%1 ")
		s = s:gsub(" de (el[ea]s?) ", " d%1 "):gsub(" em (el[ea]s?) ", " n%1 "):gsub(" de (iss?t?o) ", " d%1 "):gsub(" em (iss?t?o) ", " n%1 ")
		s = s:gsub(" de aqui ", " daqui "):gsub(" com mim ", " comigo "):gsub(" com ti ", " contigo "):gsub(" para a a ", " para a ")
	end
	s = " " .. trim(s) .. " "
	for _, d in ipairs({ "o seu", "a sua", "o teu", "a tua", "seu", "sua", "os seus", "as suas", "os teus", "as tuas", "seus", "suas" }) do
		s = s:gsub(" o que é " .. d .. " ", " qual é " .. d .. " "):gsub(" o que são " .. d .. " ", " quais são " .. d .. " ")       -- what is your ...
	end
	if not BR then s = s:gsub(" em (uma?) ", " n%1 ") end                            -- numa guilda
	s = trim(s):gsub(" de$", ""):gsub(" em$", "")
	return s, unknown, n
end

------------------------------------------------------------------------
-- Spanish -> English
------------------------------------------------------------------------
local ES_SUBJ = { eu = { "I", 1 }, tu = { "you", 2 }, voce = { "you", 3 }, voces = { "you", 5 }, ele = { "he", 3 }, ela = { "she", 3 },
	eles = { "they", 5 }, elas = { "they", 5 } }
local CLITIC = { me = "me", te = "you", lhe = "him", nos = "us", lhes = "them", se = "", o = "it", a = "it", os = "them", as = "them",
	lo = "it", la = "it", los = "them", las = "them" }
local PROCLITIC = set("me te lhe nos lhes se")          -- the ones that stand in front of a verb in chat
local CL_P = { me = 1, te = 2, nos = 4 }
local CL_SUBJ = {}
local ES_DET = { o = "the", a = "the", os = "the", as = "the", um = "a", uma = "a", uns = "some", umas = "some", meu = "my", minha = "my", meus = "my",
	minhas = "my", teu = "your", tua = "your", teus = "your", tuas = "your", seu = "your", sua = "your", seus = "your", suas = "your",
	nosso = "our", nossa = "our", nossos = "our", nossas = "our", este = "this", esta = "this", estes = "these", estas = "these",
	esse = "that", essa = "that", esses = "those", essas = "those", aquele = "that", aquela = "that", aqueles = "those", aquelas = "those",
	outro = "another", outra = "another", outros = "other", outras = "other", muitos = "many", muitas = "many", muita = "a lot of",
	algum = "some", alguma = "some", alguns = "some", algumas = "some", nenhum = "no", nenhuma = "no", cada = "each",
	todo = "all", toda = "all", todos = "all", todas = "all", mais = "more", menos = "less",
	["do"] = "of the", da = "of the", dos = "of the", das = "of the", no = "in the", na = "in the", nas = "in the", ao = "to the", aos = "to the",
	pelo = "for the", pela = "for the", pelos = "for the", pelas = "for the", num = "in a", numa = "in a", neste = "in this", nesta = "in this",
	nesse = "in that", nessa = "in that", deste = "of this", desta = "of this", desse = "of that", dessa = "of that" }
local EN_BE = { pres = { "am", "are", "is", "are", "are" }, past = { "was", "were", "was", "were", "were" } }
local EN_SUBJ = { "I", "you", nil, "we", "they" }
-- a bare "espera" is an order; a bare "funciona" is "(it) works": only these verbs are read as orders
local IMP = set("esperar vir ir convidar olhar dar dizer seguir ajudar curar correr parar entrar sair usar matar atacar pegar colocar fazer trazer escutar ouvir ficar mover ressuscitar sumonar invocar rolar puxar abrir fechar checar verificar chamar sussurrar enviar mandar deixar pular saltar mostrar linkar tankar bufar comprar vender escolher testar baixar instalar atualizar apertar clicar ativar desativar falar voltar focar trocar passar continuar tentar")
local IMP_WORD = set("vem vai diz faz sai tem da traz")
-- pronouns hung on a verb with a hyphen (ajuda-me, matá-lo, dá-mo): the ending as a pattern, and what it holds
local ENCL = { { "%-mo", { "me", "o" } }, { "%-ma", { "me", "a" } }, { "%-to", { "te", "o" } }, { "%-nos", { "nos" } }, { "%-lhes", { "lhes" } },
	{ "%-lhe", { "lhe" } }, { "%-los", { "los" }, true }, { "%-las", { "las" }, true }, { "%-lo", { "lo" }, true }, { "%-la", { "la" }, true }, { "%-no", { "lo" } },
	{ "%-na", { "la" } }, { "%-me", { "me" } }, { "%-te", { "te" } }, { "%-se", { "se" } }, { "%-os", { "los" } }, { "%-as", { "las" } },
	{ "%-o", { "lo" } }, { "%-a", { "la" } } }
local ENCL_PARTS = {}
local ING_PREP = { sem = "without", por = "for", de = "of", ao = "when" }
local MOTION = set("ir vir voltar correr andar voar chegar")
local POSS = set("meu minha meus minhas teu tua teus tuas seu sua seus suas nosso nossa nossos nossas")
local WH = set("onde aonde quem qual como quando quanto quantos quantas")
local ESTAR_ES = {}

ES_FORM["e\0"] = { { inf = "ser", mode = "pres", p = 3 } }
for form, inf in pairs({ estiver = "estar", tiver = "ter", quiser = "querer", puder = "poder", fizer = "fazer", vier = "vir", precisar = "precisar" }) do
	ES_FORM[form] = ES_FORM[form] or {}
	table.insert(ES_FORM[form], 1, { inf = inf, mode = "pres", p = 3 })
	ES_FORM[form .. "es"] = { { inf = inf, mode = "pres", p = 2 } }
end
local function verbForms(w)
	if not w then return end
	local f = ES_FORM[w]
	if f then return f end
	if not w:find("-", 1, true) then return end
	for _, c in ipairs(ENCL) do
		local stem = w:match("^(.+)" .. c[1] .. "$")
		local l = stem and ((c[3] and (ES_FORM[stem .. "r"] or ES_FORM[stem .. "s"])) or ES_FORM[stem])      -- matá-lo, matamo-lo; mata-me
		if l then return l, c[2] end
	end
end
local FRONT = set("first last next")
local LOCW = set("em no na nos nas perto longe aqui ali la ca dentro fora atras onde")
local NUMPT = set("um uma dois duas tres quatro cinco seis sete oito nove dez uns umas alguns algumas poucos poucas varios muitos")
local TIMEPT = set("segundo segundos minuto minutos hora horas dia dias semana semanas mes meses ano anos tempo")
local function pick(forms, ...)
	if not forms then return end
	for k = 1, select("#", ...) do
		local mode = select(k, ...)
		for _, a in ipairs(forms) do if a.mode == mode then return a end end
	end
end

local function EsEn(text)
	local T = prepare(text, "es")
	local n, out, unknown = #T, {}, 0
	local prev, neg, hold, lastInf, lastFix = "start", false, {}, nil, nil
	local whq, wasNeg = false, false      -- the clause opened with a question word; a "no" has been used in it
	local youSubj = false                 -- "você" was the subject: English wants "you are", not "you is"
	local cstart = 0                      -- how much was written when this clause began
	local anyQ, ingNext = nil, false      -- "alguém ...?" waits for its verb; the next verb is an -ing (thanks for waiting)
	-- does the clause that holds word j end in a question mark?
	local function asks(j)
		for k = j, #T do
			local post = T[k].post
			if post:find("%?") then return true end
			if post:find("[%.!;:]") then return false end
		end
		return false
	end
	local function W(j) local t = T[j] if t and not t.fix and not t.noun then return t.w end end
	local function glued(j) return T[j] and T[j].post == "" end
	local function emit(s) if s and s ~= "" then out[#out + 1] = s end end
	local function isNoun(j) local t = T[j] if not t then return end return t.noun or (W(j) and ES_NOUN[W(j)]) end
	local function objects(list, inf, mode)   -- clitic pronouns -> English object words
		local o = {}
		for _, c in ipairs(list) do
			local reflexive = c == "se" or (ES_REFL[inf] and CL_P[c]) or (mode == "imp" and c == "te" and ES_REFL[inf])
			if not reflexive and CLITIC[c] and CLITIC[c] ~= "" then o[#o + 1] = CLITIC[c] end
		end
		return o
	end
	-- an infinitive at j (with pronouns stuck to it): English base form + objects, next index
	local function infAt(j, p)
		local forms, encl = verbForms(W(j))
		local a = pick(forms, "inf")
		if not a then return end
		local s = ES_VERB_EN[a.inf] or T[j].o
		local list = {}
		for _, c in ipairs(encl and (encl) or {}) do if not (p and CL_P[c] == p) then list[#list + 1] = c end end   -- irme = (I) go
		local o = objects(list, a.inf, "inf")
		return s, o, j + 1, a
	end
	-- two pronouns: English puts the thing first (te lo vendo = I sell it to you)
	local function emitObjs(objs)
		if #objs == 2 and (objs[2] == "it" or objs[2] == "them") and objs[1] ~= "it" then emit(objs[2]) emit("to " .. objs[1]) return end
		for _, x in ipairs(objs) do emit(x) end
	end
	local function doForm(en, tense, p, ng, who)
		if who then    -- a question: what do you want
			if tense == "pres" and p == 3 then return (ng and "doesn't " or "does ") .. who .. " " .. en end
			if tense == "pres" then return (ng and "don't " or "do ") .. who .. " " .. en end
			return (ng and "didn't " or "did ") .. who .. " " .. en
		end
		if tense == "pres" then
			if ng then return ((p == 3) and "doesn't " or "don't ") .. en end
			return (p == 3) and en3s(en) or en
		end
		if ng then return "didn't " .. en end
		return enPast(en)
	end

	local function verb(i, forms, encl)
		local a
		local explicit = (prev == "subj" or prev == "noun")
		if encl then
			if explicit then a = pick(forms, "pres", "pret", "imperf", "inf", "ger", "imp") else a = pick(forms, "inf", "ger", "imp", "pres", "pret", "imperf") end
		elseif neg or #hold > 0 or explicit then a = pick(forms, "pres", "pret", "imperf", "imp", "inf", "ger", "part")
		elseif prev == "verb" or prev == "prep" then a = pick(forms, "inf", "ger", "part", "pres", "pret", "imperf", "imp")
		elseif prev == "start" or prev == "conj" or prev == "word" then
			a = pick(forms, "imp")
			if not a or not IMP[a.inf] or (pick(forms, "pres") and pick(forms, "pres").p ~= 3 and not IMP_WORD[W(i)]) then a = pick(forms, "pres", "pret", "imperf", "inf", "ger", "part", "imp") end
		else a = pick(forms, "pres", "pret", "imperf", "inf", "ger", "part", "imp") end
		-- "não puxa", "me dá a chave": with "não" or a pronoun and nobody named, these verbs are orders
		if not explicit and not encl and (neg or #hold > 0) then
			local im, pr = pick(forms, "imp"), pick(forms, "pres")
			local asked = (hold[1] == "me" or hold[1] == "nos") and prev == "start" and not neg
			if im and (IMP[im.inf] or asked) and (not pr or pr.p == 3) and not asks(i) then a = im end
		end
		if a.mode == "pres" and a.p == 4 and T[i].x and T[i].x:find("ámos$") then a = pick(forms, "pret") or a end     -- Portugal: wipámos = we wiped
		if a.inf == "ficar" and a.mode == "imp" and LOCW[W(i + 1) or ""] then a = pick(forms, "pres") or a end     -- fica no norte: where it is
		local inf, mode, p = a.inf, a.mode, a.p
		if youSubj and (p == 3 or p == 5) then p = 2 end             -- você tem = you have
		youSubj = false
		if prev == "noun" and p and p ~= 3 and p ~= 5 then explicit = false end   -- "que nivel eres": the noun is not the subject
		lastInf = inf
		local en = ES_VERB_EN[inf] or T[i].o
		local isBe = (inf == "ser" or inf == "estar")
		local tense = (mode == "pres") and "pres" or ((mode == "pret" or mode == "imperf") and "past") or nil
		local list = {}
		for _, c in ipairs(hold) do list[#list + 1] = c end
		if encl then for _, c in ipairs(encl) do list[#list + 1] = c end end
		local k, ng = i + 1, neg
		hold, neg = {}, false
		if ng then wasNeg = true end
		-- deja de atacar = stop attacking; sigue atacando = keep attacking
		do
			local n1 = glued(i) and W(i + 1)
			local s2, o2, k2, word
			if inf == "parar" and n1 == "de" and glued(i + 1) and #list == 0 then s2, o2, k2 = infAt(i + 2) word = "stop"
			elseif inf == "continuar" and n1 == "a" and glued(i + 1) and #list == 0 and infAt(i + 2) then s2, o2, k2 = infAt(i + 2) word = "keep"
			elseif inf == "continuar" and n1 and #list == 0 then
				local fs, en2 = verbForms(n1)
				local g = pick(fs, "ger")
				if g then s2, o2, k2, word = ES_VERB_EN[g.inf], objects(en2 and (en2) or {}, g.inf, "ger"), i + 2, "keep" end
			end
			if s2 then
				if tense then
					if not explicit then emit(EN_SUBJ[p]) end
					emit(doForm(word, tense, p, ng))
				else emit((ng and "don't " or "") .. word) end
				emit(enIng(s2))
				emitObjs(o2)
				return k2, "verb"
			end
		end
		local tail = ES_REST[inf]   -- "subir de nivel" is one verb: skip its extra words
		if tail then
			local ok = true
			for x, tw in ipairs(tail) do if W(i + x) ~= tw or not glued(i + x - 1) then ok = false break end end
			if ok then k = i + #tail + 1 end
		end
		local parts, kind = {}, "verb"
		if tense then
			local s
			if inf == "gustar" then                       -- me gusta = I like
				local who = CL_SUBJ[list[1] or ""] or { "", 3 }
				emit(who[1])
				emit(doForm("like", tense, who[2], ng))
				local s2, o2, k2 = infAt(k)
				if s2 and glued(i) then emit("to " .. s2) for _, x in ipairs(o2) do emit(x) end k = k2 end
				return k, "verb"
			end
			-- reflexive pronoun of the same person is not an object (me voy = I go)
			local objs = {}
			for _, c in ipairs(list) do
				local same = (CL_P[c] == p) or (c == "se")
				if not same and CLITIC[c] ~= "" then objs[#objs + 1] = CLITIC[c] end
			end
			local nw = glued(i) and W(k)
			local after = nw
			local thereIs, youSay = false, false
			if nw and inf == "estar" and pick(verbForms(nw), "ger") and glued(k) then after = W(k + 1) end   -- esta funcionando tu ...
			local nounAfter = after and (ES_DET[after] or ES_NOUN[after]) and not ESTAR_ES[after]
			-- a question that opens with a question word turns round in English: que nivel eres = what level are you
			local isQ = asks(i)
			local first = (prev == "start") or (#out == cstart)
			local who = whq and not explicit and p ~= 3 and EN_SUBJ[p] or nil
			-- quanto você quer = how much do you want; você precisa disso? = do you need that?
			if (whq or isQ) and prev == "subj" and #out > 0 and (whq or #out == cstart + 1) then who = table.remove(out) end
			if anyQ then who, p, anyQ = "anyone", 3, nil end                               -- alguém sabe ...? = does anyone know
			if not who and not explicit and first then
				if isQ and p ~= 3 then who = EN_SUBJ[p]                                    -- posso entrar? = can I join?
				elseif p == 3 and tense == "pres" and inf == "ter" and not isQ and #list == 0 then thereIs = true   -- tem um boss ali = there is
				elseif p == 3 and isQ then who, p = "you", 2                               -- tá pronto? precisa de ajuda? = asked of you
				elseif p == 3 and (inf == "poder" or inf == "querer") and mode == "pres" and glued(i) and W(k) then who, p = "you", 2 end   -- pode me convidar, quer vir: asked of you, with or without "?"
			end
			whq = false
			if inf == "conseguir" and nw and infAt(k) then inf = "poder" end               -- consegue vir = can come
			if inf == "ficar" and nw and LOCW[nw] then isBe = true en = "be" end           -- fica no norte = it is in the north
			if inf == "fazer" and nw and (ES_DET[nw] or ES_NOUN[nw]) and nw ~= "que" then en = "make" end      -- fazer um portal
			if who then
			elseif thereIs then
			elseif youSay then emit("you") p = 2
			elseif not explicit then
				local it = isBe and ((not nounAfter and prev ~= "wh") or (inf == "ser" and prev == "start") or LOCW[nw or ""]) and "it"
				if isBe and prev == "wh" and p == 3 and not nw then it = "it" end      -- no se donde esta = ... where it is
				emit(EN_SUBJ[p] or it or nil)
			end
			local function ask(word) return who and (word .. " " .. who) or word end
			if thereIs then
				s = ng and "there is no" or "there is"
			elseif isBe then
				s = ask(EN_BE[tense][p] .. (ng and " not" or ""))
				local g = (inf == "estar") and pick(verbForms(nw), "ger")
				local s3, o3, k3 = nil, nil, nil
				if inf == "estar" and nw == "a" and glued(k) then s3, o3, k3 = infAt(k + 1, p) end      -- Portugal: estou a fazer
				if g then s = s .. " " .. enIng(ES_VERB_EN[g.inf]) k = k + 1 kind = "verb"
				elseif s3 then s = s .. " " .. enIng(s3) for _, x in ipairs(o3) do objs[#objs + 1] = x end k = k3 kind = "verb"
				else kind = "cop" end
			elseif inf == "ir" and nw and (infAt(k) or (PROCLITIC[nw] and glued(k) and infAt(k + 1))) then                     -- vou fazer, vou te convidar
				if not infAt(k) then if CLITIC[nw] ~= "" and CL_P[nw] ~= p then objs[#objs + 1] = CLITIC[nw] end k = k + 1 end
				local s2, o2, k2 = infAt(k, p)
				s = ask(EN_BE[tense][p] .. (ng and " not" or "")) .. " going to " .. s2
				for _, x in ipairs(o2) do objs[#objs + 1] = x end
				k = k2
				lastInf = select(4, infAt(k - 1, p)).inf
			elseif inf == "ter" and (nw == "que" or nw == "de") and glued(k) and infAt(k + 1) then
				local s2, o2, k2 = infAt(k + 1, p)
				s = doForm("have", tense, p, ng, who) .. " to " .. s2
				for _, x in ipairs(o2) do objs[#objs + 1] = x end
				k = k2
			elseif inf == "poder" or inf == "dever" then
				if inf == "poder" then s = (tense == "pres") and (ng and "can't" or "can") or (ng and "couldn't" or "could")
				else s = ng and "shouldn't" or "should" end
				s = ask(s)
				local s2, o2, k2, a2 = infAt(k, p)
				if s2 and nw then s = s .. " " .. s2 for _, x in ipairs(o2) do objs[#objs + 1] = x end k = k2 lastInf = a2.inf end
			elseif inf == "haver" then
				s = ask(((p == 3) and "has" or "have") .. (ng and " not" or ""))
				local pp = pick(verbForms(nw), "part")
				if pp then s = s .. " " .. enPP(ES_VERB_EN[pp.inf]) k = k + 1 end
			else
				if en:find(" ") and #objs == 0 and not nw then en = (split2(en)) end   -- "wait for" with nothing after it
				s = doForm(en, tense, p, ng, who)
				local kk = k
				if nw == "a" and glued(kk) then kk = kk + 1 end
				local s2, o2, k2, a2 = infAt(kk, p)
				if s2 and nw and (kk == k or glued(k)) then
					lastInf = a2.inf
					s = s .. " to " .. s2
					for _, x in ipairs(o2) do objs[#objs + 1] = x end
					k = k2
				end
			end
			emit(s)
			emitObjs(objs)
			return k, kind
		end
		local objs = objects(list, inf, mode)
		do local nw = glued(i) and W(k) if inf == "fazer" and nw and (ES_DET[nw] or ES_NOUN[nw]) then en = "make" end end
		if en:find(" ") and #objs == 0 and not (glued(i) and W(k)) then en = (split2(en)) end
		if mode == "inf" and ingNext then emit(enIng(en)) ingNext = false
		elseif mode == "inf" then emit(((lastFix or ""):match("like$") and prev == "verb") and ("to " .. en) or en)
		elseif mode == "ger" then emit(enIng(en))
		elseif mode == "part" then emit(enPP(en))
		else emit((ng and "don't " or "") .. en) end
		emitObjs(objs)
		return k, "verb"
	end

	local function nounPhrase(i)
		local j, det, adjs, noun = i, nil, {}, nil
		local w = W(j)
		if w and ES_DET[w] then det = ES_DET[w] j = j + 1 end
		while T[j] and (j == i or glued(j - 1)) and W(j) and ES_ADJ[W(j)] and not ES_NOUN[W(j)] and glued(j) and (isNoun(j + 1) or ES_ADJ[W(j + 1) or ""]) do
			adjs[#adjs + 1] = ES_ADJ[W(j)]
			j = j + 1
		end
		if T[j] and (j == i or glued(j - 1)) then noun = isNoun(j) end
		local parts = {}
		if det then parts[1] = det end
		if not noun then
			if T[j] and (j == i or glued(j - 1)) and W(j) and ES_ADJ[W(j)] then parts[#parts + 1] = ES_ADJ[W(j)] j = j + 1 emit(table.concat(parts, " ")) return j, "adj" end
			if j == i then j = i + 1 end
			emit(table.concat(parts, " "))
			return j, "det"
		end
		j = j + 1
		while T[j] and glued(j - 1) and W(j) and ES_ADJ[W(j)] and not FRONT[ES_ADJ[W(j)]] do     -- (mata os adds primeiro: "first" is not about the adds)
			adjs[#adjs + 1] = ES_ADJ[W(j)]
			j = j + 1
		end
		local mod
		if W(j) == "de" and glued(j - 1) and glued(j) and isNoun(j + 1) then mod = isNoun(j + 1).en j = j + 2 end
		for _, a in ipairs(adjs) do parts[#parts + 1] = a end
		if mod then parts[#parts + 1] = mod end
		parts[#parts + 1] = (noun.n == "p") and enPlural(noun.en) or noun.en
		emit(table.concat(parts, " "))
		return j, "noun"
	end

	local i = 1
	while i <= n do
		local t, mark = T[i], #out
		local w = W(i)
		local nexti, kind
		if t.noun then nexti, kind = nounPhrase(i)
		elseif t.fix then
			emit(t.fix) nexti, kind = i + 1, t.kind or "word" lastFix = t.fix
			if t.fix == "let's go" then kind, lastInf = "verb", "ir" end
			ingNext = t.fix:find(" for$") and true or false
			if prev == "start" and (t.fix:find("^what ") or t.fix:find("^how ") or t.fix:find("^which") or t.fix:find("^who") or t.fix == "where is there") then kind = "wh" end
			if prev == "start" and (t.fix == "why" or t.fix == "where" or t.fix:find("^how m") or t.fix == "what") then kind = "wh" end
		else
			local forms, encl = verbForms(w)
			local nxw = glued(i) and W(i + 1)
			local nextVerb = nxw and verbForms(nxw) and not (ES_NOUN[nxw] and not ES_FORM[nxw])
			local nounNext = glued(i) and (isNoun(i + 1) or (nxw and ES_ADJ[nxw]))
			local nn = ES_NOUN[w]
			local partOnly = forms and not encl and not pick(forms, "pres", "pret", "imperf", "inf", "ger", "imp")
			if w == "ter" and prev == "verb" and (lastInf == "vir" or lastInf == "ir") then nexti, kind = i + 1, prev     -- vir ter a = come to
			elseif w == "alguem" and nextVerb and asks(i) and (prev == "start" or #out == cstart) then anyQ = true nexti, kind = i + 1, prev
			elseif w == "qual" and nxw and (POSS[nxw] or ((nxw == "o" or nxw == "a") and POSS[W(i + 2) or ""])) then emit("what is") kind = "wh"     -- qual seu nível
			elseif w == "qual" and nxw == "e" then emit("what") kind = "wh"
			elseif (w == "faz" or w == "ha") and nxw and (nxw:match("^%d") or NUMPT[nxw]) and TIMEPT[W(i + 2) or ""] then emit("for") kind = "prep"   -- jogo faz dois anos
			elseif w == "mesmo" and (i == n or t.post ~= "") and prev ~= "det" and prev ~= "start" then emit("really")
			elseif ES_SUBJ[w] and ES_SUBJ[w][2] == 3 and w ~= "voce" and prev == "verb" then emit((w == "ele") and "him" or "her") kind = "noun"
			elseif ES_SUBJ[w] and ES_SUBJ[w][2] == 5 and w ~= "voces" and prev == "verb" then emit("them") kind = "noun"
			elseif w == "nao" and T[i + 1] and T[i + 1].fix and T[i + 1].fix:match("^I am ") and glued(i) then
				emit((T[i + 1].fix:gsub("^I am ", "I am not "))) nexti = i + 2                -- não estou pronto
			elseif w == "nos" and t.x ~= w then emit("we") kind = "subj"                      -- nós
			elseif w == "nos" and nounNext then emit("in the") kind = "det"
			elseif w == "para" and nxw == "de" then nexti, kind = verb(i, forms)           -- para de atacar
			elseif w == "para" and (i == n or t.post ~= "") and prev == "start" then emit("stop")
			elseif w == "para" and prev == "verb" and MOTION[lastInf or ""] then emit("to") kind = "prep"
			elseif (w == "nao" or w == "nunca" or w == "nem") and nxw and (nextVerb or PROCLITIC[nxw]) and (not ES_DET[nxw] or nxw == "e") then
				neg = true nexti, kind = i + 1, prev
			elseif w == "e" and (t.x ~= w or neg or prev == "subj" or prev == "wh" or (prev == "noun" and nxw and ((ES_ADJ[nxw] and not ES_NOUN[nxw]) or nxw == "muito"))
				or (prev == "start" and nxw and (POSS[nxw] or nxw == "um" or nxw == "uma" or nxw == "muito" or nxw == "so" or (ES_ADJ[nxw] and not ES_NOUN[nxw])))) then
				nexti, kind = verb(i, ES_FORM["e\0"])                    -- é = is (often typed without its accent)
			elseif w == "muito" and nxw and (ES_ADJ[nxw] or ES_WORD[nxw] == "good") then emit("very") kind = "word"
			elseif w == "muito" and nxw and ES_NOUN[nxw] then emit("a lot of") kind = "det"
			elseif w == "a" and t.x ~= w and nounNext then emit("to the") kind = "det"     -- à
			elseif w == "a" and prev == "verb" and MOTION[lastInf or ""] and nounNext then emit("to the") kind = "det"
			elseif PROCLITIC[w] and nxw and (nextVerb or PROCLITIC[nxw]) and not (ES_DET[w] and ES_NOUN[nxw]) and not (w == "se" and prev == "start") then
				hold[#hold + 1] = w nexti, kind = i + 1, prev
			elseif ES_SUBJ[w] and (w ~= "tu" or nextVerb) then
				emit(ES_SUBJ[w][1]) nexti, kind = i + 1, "subj"
				youSubj = (ES_SUBJ[w][1] == "you")
			elseif (w == "para" or (w == "a" and prev ~= "verb")) and nxw and pick(ES_FORM[nxw], "inf") and not ES_NOUN[nxw] then
				local s2, o2, k2 = infAt(i + 1)
				emit("to " .. s2) for _, x in ipairs(o2) do emit(x) end
				nexti, kind = k2, "verb"
			elseif ING_PREP[w] and nxw and pick(ES_FORM[nxw], "inf") and not ES_NOUN[nxw] then
				local s2, o2, k2 = infAt(i + 1)
				emit(ING_PREP[w] .. " " .. enIng(s2)) for _, x in ipairs(o2) do emit(x) end
				nexti, kind = k2, "verb"
			elseif (w == "esta" or w == "estas") and (prev == "noun" or prev == "subj" or prev == "wh" or t.x ~= w or not (glued(i) and isNoun(i + 1))) then nexti, kind = verb(i, forms)
			elseif prev == "cop" and ES_ADJ[w] and not nn then nexti, kind = nounPhrase(i)      -- estan llenas: full, not "you fill"
			elseif w == "ainda" and (wasNeg or nxw == "nao") then emit("yet") if nxw == "nao" then out[#out] = "not yet" nexti = i + 2 end
			elseif w == "porque" and prev == "start" and text:find("%?") then emit("why") kind = "wh"
			elseif w == "como" and prev == "start" and text:find("%?") then emit("how") kind = "wh"
			elseif w == "de" and prev == "cop" and lastInf == "ser" then emit("from") kind = "prep"
			elseif ES_DET[w] and (nounNext or (nxw and POSS[nxw] and (w == "o" or w == "a" or w == "os" or w == "as"))) then nexti, kind = nounPhrase(i)
			elseif w == "que" and (prev == "start" or t.x ~= w) then emit("what") kind = "wh"
			elseif ES_WORD[w] and not (forms and (prev == "subj" or neg or #hold > 0)) then
				emit(ES_WORD[w]) kind = WH[w] and "wh" or (ES_WORD[w] == "and" or ES_WORD[w] == "or" or w == "mas" or w == "porque" or w == "que" or w == "se") and "conj" or (w == "de" or w == "em" or w == "com" or w == "por" or w == "sem" or w == "para" or w == "a") and "prep" or "word"
			elseif ES_ADJ[w] and (not forms or partOnly) then nexti, kind = nounPhrase(i)
			elseif forms and not encl and not (nn and (prev == "det" or prev == "adj" or prev == "prep" or prev == "verb")) then nexti, kind = verb(i, forms)
			elseif ES_DET[w] or nn or ES_ADJ[w] then nexti, kind = nounPhrase(i)
			elseif forms then nexti, kind = verb(i, forms, encl)
			else
				if w:find("%a") and not w:find("%d") and not t.o:find("^%u") then unknown = unknown + 1 end     -- (a name is not a word to know)
				emit(t.o)
			end
		end
		nexti = nexti or (i + 1)
		local last = T[nexti - 1]
		if #out > mark then
			out[mark + 1] = t.pre .. out[mark + 1]
			out[#out] = out[#out] .. last.post
		elseif last.post ~= "" and #out > 0 then out[#out] = out[#out] .. last.post end
		if kind == "wh" and prev == "start" then whq = true end
		prev = kind or "word"
		if last.post:find("[%.,!%?;:]") then prev, neg, hold, whq, wasNeg = "start", false, {}, false, false cstart = #out anyQ = nil end
		i = nexti
	end
	local s = " " .. table.concat(out, " ") .. " "
	for _, d in ipairs({ "the", "a", "an", "this", "that", "my", "your", "our", "their" }) do s = s:gsub(" is it " .. d .. " ", " is " .. d .. " ") end
	-- precisar de, gostar de: English has no "of" there
	for _, d in ipairs({ "my", "your", "our" }) do s = s:gsub(" the " .. d .. " ", " " .. d .. " ") end          -- na nossa guilda
	s = s:gsub(" join in ", " join "):gsub(" enter in ", " enter "):gsub(" joins in ", " joins ")
	s = s:gsub(" makes? raid ", " raid "):gsub(" do raid ", " raid "):gsub("(%d+) of gold", "%1 gold"):gsub(" where is $", " where it is ")
	if s:find("n't ") or s:find(" not ") then s = s:gsub(" nothing", " anything") end
	if s:find("?", 1, true) then s = s:gsub(" some ", " any "):gsub(" someone ", " anyone ") end
	for _, v in ipairs({ "need", "needs", "needed", "like", "likes", "liked" }) do s = s:gsub(" " .. v .. " of the ", " " .. v .. " the "):gsub(" " .. v .. " of ", " " .. v .. " ") end
	s = s:gsub(" a ([aeiou])", " an %1"):gsub(" i ", " I ")
	return trim(s), unknown, n
end

------------------------------------------------------------------------
-- public
------------------------------------------------------------------------
-- returns the translation, how many words were not known, and how many words there were
return EnEs, EsEn, ES_ANY, function(x) return plain(lower(x)) end
end   -- Build

------------------------------------------------------------------------
-- public
------------------------------------------------------------------------
-- a phrasebook is only built when it is first used. Reading is the same in both, so whichever is there reads
local impl = {}
local function Ready(var)
	if not impl[var] then impl[var] = { Build(var) } end
	return impl[var]
end
local function Reader() return impl.br or impl.pt or Ready("br") end
-- returns the translation, how many words were not known, and how many words there were
function PT.Translate(text, from, to)
	if from == "en" and (to == "br" or to == "pt") then return Ready(to)[1](text) end
	if to == "en" and (from == "br" or from == "pt") then return Reader()[2](text) end
end
-- every Portuguese word the phrasebooks know: { word = true }, written without accents
function PT.Known() return Reader()[3] end
-- which language a line is in: "en", "es", "pt" or nil (can't tell). It counts the words only one of the three has;
-- Spanish and Portuguese share many, so when those two tie, "prefer" decides ("es", "br" or "pt")
function PT.Detect(text, prefer)
	local R = Reader()
	local norm, P = R[4], R[3]
	local EN, ES = ShaggyPhrasebook.Known("en"), ShaggyPhrasebook.Known("es")
	text = text:gsub("%b[]", " "):gsub("¿", " "):gsub("¡", " ")
	local total, en, es, pt, both = 0, 0, 0, 0, 0
	for raw in text:gmatch("%S+") do
		local w = norm(raw):gsub("^%p+", ""):gsub("%p+$", "")
		if w:find("%a") and not w:find("%d") then
			total = total + 1
			local one = w:match("s$") and w:sub(1, -2)
			local e, s, p = EN[w] or (one and EN[one]), ES[w] or (one and ES[one]), P[w] or (one and P[one]) or w:match("^kk+$")
			if e and not s and not p then en = en + 1
			elseif not e then
				if s and p then both = both + 1 elseif s then es = es + 1 elseif p then pt = pt + 1 end
			end
		end
	end
	if total == 0 then return end
	local foreign = es + pt + both
	if foreign > en and ((foreign >= 2 and foreign * 3 >= total) or (total <= 3 and en == 0)) then
		if pt > es then return "pt" elseif es > pt then return "es" end
		if prefer == "br" or prefer == "pt" then return "pt" end
		return "es"
	end
	if en > foreign and ((en >= 2 and en * 3 >= total) or (total <= 3 and foreign == 0)) then return "en" end
end
