module Ficha2 where 
import Data.Char

dobros :: [Float] -> [Float]
dobros [] = []
dobros (h:t) = h * 2 : dobros t 

numOcorre :: Char -> String -> Int 
numOcorre _ [] = 0 
numOcorre c (h:t) = if c == h then 1 + numOcorre c t 
                    else numOcorre c t 

positivos :: [Int] -> Bool 
positivos [] = True
positivos (h:t) = if h >= 0 && positivos t then True 
                  else False 

soPos :: [Int] -> [Int] 
soPos [] = []
soPos (h:t) = if h<0 then t 
              else h: soPos t  

somaNeg :: [Int] -> Int 
somaNeg [] = 0 
somaNeg (h:t) = if h<0 then h + somaNeg t 
                else somaNeg t 

tresUlt :: [a] -> [a]
tresUlt [] = []
tresUlt (h:t) = if length t < 3 then h:t 
                else tresUlt t 

segundos :: [(a,b)] -> [b]
segundos [] = [] 
segundos ((h1,h2):t) = h2 : segundos t 

nosPrimeiros :: (Eq a) => a -> [(a,b)] -> Bool 
nosPrimeiros x [] = False 
nosPrimeiros x ((h1,h2):t) |x == h1 = True 
                           |nosPrimeiros x t = True 
                           |otherwise = False 

sumTriplos :: (Num a, Num b, Num c) => [(a,b,c)] -> (a,b,c)
sumTriplos [] = (0,0,0)
sumTriplos ((h1,h2,h3):t) = (h1 +s1, h2 + s2, h3 + s3)
       where (s1,s2,s3) = sumTriplos t 


soDigitos :: [Char] -> [Char] 
soDigitos [] = []
soDigitos (h:t) |isDigit h = h : soDigitos t 
                |otherwise = soDigitos t 

minusculas :: [Char] -> Int 
minusculas [] = 0 
minusculas (h:t) |isLower h = 1 + minusculas t
                 |otherwise = minusculas t 

nums :: String -> [Int] 
nums " " = []
nums (h:t) |isDigit h = digitToInt h : nums t
           |otherwise = nums t


type Polinomio = [Monomio]
type Monomio = (Float, Int)

conta :: Int -> Polinomio -> Int 
conta n [] = 0
conta n ((c,e):t) = if n == e then 1 + conta n t 
                    else conta n t 

grau :: Polinomio -> Int 
grau [] = 0 
grau ((c,e):t) = if e > grau t then e 
                 else grau t 

selgrau :: Int -> Polinomio -> Polinomio 
selgrau x [] = []
selgrau x ((c,e):t) = if x == e then (c,e) : selgrau x t 
                      else selgrau x t 

deriv :: Polinomio -> Polinomio 
deriv [] = []
deriv ((c,e):t) | e == 0 = deriv t
                | otherwise = (c *fromIntegral e, e-1) : deriv t

calcula :: Float -> Polinomio -> Float 
calcula x [] = 0
calcula x ((c,e):t) = c * (x ^ e ) + calcula x t

simp :: Polinomio -> Polinomio 
simp [] = []
simp ((c,e):t) = if c ==0 then simp t 
                else (c,e) : simp t 

mult :: Monomio -> Polinomio -> Polinomio 
mult _ [] = []
mult (c1,e1) ((c2,e2):t) = (c1 *c2, e1 + e2) : mult (c1,e1) t 

normaliza :: Polinomio -> Polinomio 
normaliza [] = []
normaliza ((c,e):t) = normalizaAux (c,e) (normaliza t)

normalizaAux :: Monomio -> Polinomio -> Polinomio 
normalizaAux m [] = [m]
normalizaAux (c1,e1) ((c,e):t) |e1 == e = (c1 + c,e) :t
                               |otherwise = (c,e) : normalizaAux (c,e) t

soma :: Polinomio -> Polinomio -> Polinomio 
soma p [] = p
soma [] p = p 
soma ((c,e):t) p = somaAux (c,e) (soma t p)

somaAux :: Monomio -> Polinomio -> Polinomio 
somaAux m [] = [m]
somaAux (c1,e1) ((c,e):t) |c1 == c = (c1 + c,e) :t 
                          |otherwise = (c,e) :somaAux (c1,e1) t 

produto :: Polinomio -> Polinomio -> Polinomio 
produto [] [] = []
produto (m:t) p = (mult m p) ++ produto t p

ordena :: Polinomio -> Polinomio 
ordena [] = []
ordena (m:t) = insere m (ordena t)

insere :: Monomio -> Polinomio -> Polinomio 
insere m [] = [m]
insere (c1,e1) ((c,e):t) | e > e1 = (c1,e1) : (c,e) :t 
                         |otherwise = (c,e) : insere (c1,e1) t

equiv :: Polinomio -> Polinomio -> Bool 
equiv p1 p2 = ordena (normaliza p1) == ordena (normaliza p2)