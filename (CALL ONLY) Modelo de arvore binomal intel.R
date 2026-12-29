##CARREGANDO BIBLIOTECAS##
library(pacman)
pacman::p_load(dplyr,quantmod,ipeadatar,jsonlite)

##CARREGANDO DADOS##

#carregando intel
intc<-as.data.frame(getSymbols("INTC", src = "yahoo", from = "2025-01-01"))

intc<-(as.data.frame(INTC))

##TRANSFORMANDO DADOS##
intc<-intc%>%
  select(#removendo valores que não irão ser usados
    -INTC.Open,
    -INTC.High, 
    -INTC.Low, 
    -INTC.Volume)

ultimo_fechamento <- tail(intc$INTC.Close, 1)

#carregando fedfunds
url <- "https://markets.newyorkfed.org/api/rates/unsecured/effr/last/5.json"

fed <- fromJSON(url)$refRates

## Última taxa disponível
ultima_fed <- fed$percentRate[1]

## Data de referência
data_fed <- fed$effectiveDate[1]

fed<-fed%>%
  select(
    -effectiveDate,
    -type,
    -percentPercentile1,
    -percentPercentile25,
    -percentPercentile75,
    -percentPercentile99,
    -targetRateFrom,
    -targetRateTo,
    -volumeInBillions,
    -revisionIndicator
         )
ultimofed<-fed[nrow(fed),]

strike <- as.numeric(readline(prompt = "Defina o strike (EXEMPLO: 100): "))
s0 <- as.numeric(ultimo_fechamento)
retornos <- na.omit(diff(log(intc$INTC.Adjusted)))
variancia <- var(retornos)
sigma <- sqrt(variancia) * sqrt(252) # Volatilidade anualizada
t <- 1 # Horizonte em anos
n <- 4 # Número de períodos
delta_t <- t/n
taxa <- ultimofed
r <- log(1 + taxa/100) # Taxa contínua anual
n_retornos <- length(retornos)
j <- 0:n # Número de altas possíveis
baixas <- sum(retornos < 0) # Número de baixas históricas
premio <- as.numeric(readline(prompt = "Digite o prêmio da opção (EXEMPLO: 10): "))
## PS: Ask para compra e Bid para venda

##Calculando o fator de subida##
u<-exp(sigma*sqrt(delta_t))

##Calculando o fator de queda##
d<-1/u

##Fórmula geral##
snj<-s0*(u^j)*d^(n-j)

snj

##calculando as probabilidades neutras ao risco##
p <- (exp(r * delta_t) - d)/(u - d)
p

q<-1-p
q
##Calculando as probabilidades de cada cenario final##
p2<-p*p#duas altas
p2

pq<-p*q#uma alta e uma queda
pq

qq<-q*q#duas baixas
qq

##Criando matriz binomal##
arvore<-matrix(NA,nrow = n+1, ncol = n+1)
for (i in 0:n) {
  
  for (j in 0:i) {
    
    arvore[j+1, i+1] <- s0 * u^j * d^(i-j)
    
  }
  
}
colnames(arvore) <- paste0("T", 0:n)
rownames(arvore) <- paste0("Altas_", 0:n)

arvore

#preço final
st <- arvore[,n+1]
st

##Payoff##
payoff<-pmax(st - strike , 0)

payoff

##lucro final##
lucro<-payoff-premio

lucro

##matriz de payoff##
arvore_payoff<-matrix(NA, nrow = n+1, ncol = n+1)
arvore_payoff[,n+1]<- pmax(st-strike,0)
round(arvore_payoff,2)

##backward Induction##
arvore_backward<-matrix(NA,nrow = n+1,ncol = n+1)
arvore_backward[, n+1] <- arvore_payoff[, n+1]

## Realizando a indução retroativa
for (i in n:1) {
  
  for (j in 1:i) {
    
    arvore_backward[j,i] <- exp(-r * delta_t) *
      (p * arvore_backward[j+1,i+1] +
         q * arvore_backward[j,i+1])
    
  }
}

## Nomeando linhas e colunas
colnames(arvore_backward) <- paste0("T", 0:n)
rownames(arvore_backward) <- paste0("Altas_", 0:n)

## Visualizando
round(arvore_backward, 2)

premio_teorico <- arvore_backward[1,1] #Esse será o preço da call hoje
premio_teorico

diferenca_premio <- premio_teorico - premio

diferenca_premio_percentual <- (premio_teorico/premio - 1)*100

diferenca_premio
diferenca_premio_percentual