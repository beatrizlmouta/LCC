module Ficha3 where 
import Ficha1 (Hora, horaValida, horaDepois, difHoras, min2hora, Ponto(..), posx, posy, Figura(..), area)


type Etapa = (Hora,Hora)
type Viagem = [Etapa]

etapaBemConstruida :: Etapa -> Bool 
etapaBemConstruida (h1,h2) = horaValida h1 && horaValida h2 && horaDepois h2 h1  

viagemBemConstruida :: Viagem -> Bool 
viagemBemConstruida [] = True 
viagemBemConstruida [h] = etapaBemConstruida h 
viagemBemConstruida ((h1,h2): (h3,h4):t) = etapaBemConstruida (h1,h2) && viagemBemConstruida t && h3 `horaDepois` h2 

partidaEchegada :: Viagem -> (Hora, Hora)
partidaEchegada [(h1,h2)] = (h1,h2)
partidaEchegada ((h1,h2):t) = (h1, snd(last t)) 

tempoViagemEfetiva :: Viagem -> Hora 
tempoViagemEfetiva  [] = (0,0)
tempoViagemEfetiva  ((h1,h2):t) = adicionaHoras (min2hora (difHoras h2 h1)) (tempoViagemEfetiva  t)

adicionaHoras :: Hora -> Hora -> Hora 
adicionaHoras (h1, m1) (h2, m2) = (h1 + h2 + hExtra, mod (m1 + m2)60)
    where hExtra = div (m1 + m2) 60 

tempoTotalEspera :: Viagem -> Hora
tempoTotalEspera ((h1,h2):(h3,h4):t) = adicionaHoras (min2hora (difHoras h3 h2)) (tempoTotalEspera ((h3,h4):t))
tempoTotalEspera _ = (0,0)

tempoTotalViagem :: Viagem -> Hora 
tempoTotalViagem v = (min2hora( difHoras hf hi)) 
     where (hi,hf) = partidaEchegada v 


type Poligonal = [Ponto]

compLinhaPol :: Poligonal -> Double 
compLinhaPol [] = 0 
compLinhaPol (p1:p2:t) = distancia p1 p2 + compLinhaPol (p2:t)

distancia :: Ponto -> Ponto ->Double 
distancia p1 p2 = sqrt ((x2-x1)^2 + (y2-y1)^2)
    where x1 = posx p1 
          y1 = posy p1 
          x2 = posx p2 
          y2 = posy p2 

linhaFechada :: Poligonal -> Bool 
linhaFechada (h:t) = length (h:t) >= 3 && h ==  last t 
linhaFechada [] = False 

triangula :: Poligonal -> [Figura]
triangula (p1:p2:p3:ps) | p1 == p3 = []
                        | otherwise = Triangulo p1 p2 p3 : triangula (p1:p3:ps)
triangula [] = []

areaPol :: Poligonal -> Double 
areaPol p = areaTris (triangula p)

areaTris :: [Figura] -> Double 
areaTris [] = 0 
areaTris (h:t) = area h + areaTris t 

mover :: Poligonal -> Ponto -> Poligonal 
mover poligonal ponto = ponto : poligonal 

zoom :: Double -> Poligonal -> Poligonal 
zoom z (h:t) = mover (doZoom z h t) h 

doZoom :: Double -> Ponto -> Poligonal -> Poligonal 
doZoom z p [] = []
doZoom z p (h:t) = Cartesiano ((x - xp) * z + xp) ((y - yp) * z + yp) : doZoom z p t 
     where x = posx h 
           y = posy h 
           xp = posx p 
           yp = posy p 


data Contacto = Casa Integer 
              | Trab Integer 
              | Tlm Integer 
              | Email String 
              deriving (Show, Eq)

type Nome = String 
type Agenda = [(Nome, [Contacto])]

acrescEmail :: Nome -> String -> Agenda -> Agenda
acrescEmail nome email [] = [(nome, [Email email])]
acrescEmail nome email ((n, cs):t)
    | nome == n && elem(Email email) cs = (n, cs) : t
    | nome == n = (n, Email email : cs) : t
    | otherwise = (n, cs) : acrescEmail nome email t

verEmails :: Nome -> Agenda -> Maybe [String] 
verEmails _ [] = Nothing 
verEmails nome ((n,cs):t)| nome == n = Just (soEmails cs)
                         | otherwise = verEmails nome t 

soEmails :: [Contacto] -> [String]
soEmails [] = []
soEmails (Email email : t) = email : soEmails t 
soEmails (_:t) = soEmails t 

consTelefs :: [Contacto] -> [Integer]
consTelefs [] = []
consTelefs (Email _ : t) = consTelefs t 
consTelefs (Casa casa : t) = casa : consTelefs t 
consTelefs (Trab trabalho : t) = trabalho : consTelefs t 
consTelefs (Tlm telemovel : t) = telemovel : consTelefs t 

casa :: Nome -> Agenda -> Maybe Integer 
casa _ [] = Nothing 
casa nome ((n,cs):t)| nome == n = soCasa cs 
                    |otherwise = casa nome t 

soCasa :: [Contacto] -> Maybe Integer 
soCasa [] = Nothing 
soCasa (Casa casa :t) = Just casa
soCasa (_:t) = soCasa t  


type Dia = Int 
type Mes = Int 
type Ano = Int 

data Data = D Dia Mes Ano 
     deriving Show 

type TabDN = [(Nome,Data)]

procura :: Nome -> TabDN -> Maybe Data 
procura nome [] = Nothing 
procura nome ((n,d):t)| nome == n = Just d 
                      | otherwise = procura nome t 

idade :: Data -> Nome -> TabDN -> Maybe Int 
idade _ _ [] = Nothing 
idade (D dx mx ax) nome ((n, D d m a): t)| nome == n = Just (calculaIdade (D d m a) (D dx mx ax))
                                         | otherwise = idade (D dx mx ax) nome t

calculaIdade :: Data -> Data -> Int 
calculaIdade (D dn mn an) (D d m a)= if m >mn || m == mn && d> dn then a - an else a - an - 1 

anterior :: Data -> Data -> Bool 
anterior (D d1 m1 a1) (D d2 m2 a2) = a1 < a2 || (a1 == a2 && m1<m2) || (a1== a2 && m1 ==m2 && d1<d2)

ordena :: TabDN -> TabDN
ordena [] = []
ordena ((n,d):t) = insereDN (n,d) (ordena t)

insereDN :: (Nome, Data) -> TabDN -> TabDN
insereDN (n,d) [] = [(n,d)]
insereDN (n,d) ((nh,dh):t)| anterior d dh = (n,d) : (nh,dh) : t    
                          | otherwise = (nh, dh) : insereDN (n, d) t 

porIdade :: Data -> TabDN -> [(Nome,Int)]
porIdade dataa ((n,d):t) = porIdadeAux dataa (ordena ((n,d):t))

porIdadeAux :: Data -> TabDN -> [(Nome, Int)]
porIdadeAux _ [] = []
porIdadeAux dataa ((nh,dh):t) = porIdadeAux dataa t ++ [(nh, calculaIdade dh dataa)]