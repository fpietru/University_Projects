# classics
library(survival)
library(car)

# plotting
library(ggplot2)
library(survminer)


# multistate
library(mstate)
library(cmprsk)
library(etm)


########################################################
# Example 0 synthetic

msdf<-data.frame(id=1:10, tte=c(1:9,9), status=c(1,1,1,0,1,1,1,1,0,0))
n<-10

# we will add time 0
Tvec<-c(0,msdf$tte)
atrisk<-c(sapply(1:length(Tvec), FUN=function(i) sum(msdf$tte >= Tvec[i])))

events<-c(0,msdf$status)
dHhat<-events/atrisk
Hhat<-cumsum(dHhat)

1-dHhat

# recall the formula for \hat{S}
Shat<-cumprod(1-dHhat)
exp(-Hhat)  # notice the difference, 
-log(Shat)


# basic plot
plot(Tvec, Shat, type="s", ylim=c(0,1), col="blue")
abline(h=0.5, col="blue", lty=2)


# now use survival library to calculate KM curves
Surv(msdf$tte, msdf$status)

km0.fit<-survfit(Surv(msdf$tte, msdf$status) ~ 1, data=msdf)
km0.fit   # median
summary(km0.fit)   # the curve and std error (+CI)


plot(km0.fit, lty = c("solid"), col = c("black", "grey"), xlab = "Time to event", ylab = "Survival Probabilities", conf.int=F, conf.type="log-log", cumhaz=FALSE)

lines(Tvec, Shat, type="s", ylim=c(0,1), col="green", lty=2)

plts0 <- ggsurvplot(km0.fit, data= msdf, conf.int=T, 
	xlab="t", ylab="S(t)", 
	xlim=c(0,10),
	legend="none",legend.title="", 
	surv.median.line="hv", surv.scale="percent", break.x.by=1,
	risk.table=T, 
	tables.height = 0.18,
 	tables.theme = theme_cleantable(),
 	cumcensor=F,
 	# ncensor.plot = T,  
 	font.y=24,
 	font.x=16,
 	font.tickslab=16,
 	risk.table.fontsize=6,
	palette = c("gray1", "#4f81bd"),
	#palette=c("royalblue4","turquoise"),
	#palette=c(lancet),
	ggtheme = theme_gray() 
	)
	
plts0	


# cumulative hazard
plot(Tvec, Hhat, type="s", col="blue", ylim=c(0,1.5))


ggsurvplot(km0.fit, data= msdf,
          conf.int = F,
          break.x.by=1,
          risk.table=T, 
          risk.table.col = "strata", # Change risk table color by groups
          ggtheme = theme_bw(), # Change ggplot2 theme
          palette = c("gray1", "#4f81bd"),
          xlim = c(0, 10),
          fun = "cumhaz")


########################################################
# Example 1 drug addicts, relapse

addicts <- read.csv("addicts2.csv", header=T)


addicts2$survt <- as.numeric(as.Date(addicts2$end) - as.Date(addicts2$arrived))



km.fit<-survfit(Surv(addicts$survt, addicts$status) ~ clinic, data=addicts)

summary(km.fit)

plot(km.fit, lty = c("solid", "dashed"), col = c("black", "grey"), xlab = "Survival Time In Days", ylab = "Survival Probabilities", conf.int=F, conf.type="log-log")


legend("topright", c("Clinic 1", "Clinic 2"), lty = c("solid", "dashed"), col = c("black", "grey"))

# nicer plot
plts1 <- ggsurvplot(km.fit, data= addicts, conf.int=T, 
	xlab="Days", ylab="Survival probability", 
	legend.labs=c("clinic 1","clinic 2"),
	xlim=c(0,1000),
	legend="none",legend.title="", 
	surv.median.line="hv", surv.scale="default", break.x.by=100,
	risk.table=FALSE, 
	tables.height = 0.18,
 	tables.theme = theme_cleantable(),
 	font.y=24,
 	font.x=16,
 	font.tickslab=16,
 	risk.table.fontsize=6,
	palette = c("gray1", "#4f81bd"),
	pval=TRUE,
 	pval.size=5,
	pval.coord=c(800,1),
	#fun="event",   # "event" for cum-haz
	ggtheme = theme_gray() 
	)
	
plts1	

# toggle risk.table=T
# set fun to "cumhaz", "event"
# "event" plots cumulative events (f(y) = 1-y), 
# "cumhaz" plots the cumulative hazard function (f(y) = -log(y))

# check if prison sentence makes a (significant) difference for the probability of a relapse



########################################################
# Example 2 smoking relapse

# a study to evaluate extended duration of a triple-medication combination versus therapy with the nicotine patch alone in smokers with medical illnesses. Patients with a history of smoking were randomly assigned to the triple-combination or patch therapy and followed for up to six months. The primary outcome variable was time from randomization until relapse (return to smoking); individuals who remained non-smokers for six months were censored. 


psdf<-read.csv("smoking.csv", header=T)
head(psdf)
unique(psdf$grp)


Surv(psdf$ttr, psdf$relapse)


km1.fit<-survfit(Surv(psdf$ttr, psdf$relapse) ~ 1, data=psdf)
km1.fit

# median survival
# 49 (25, 75)

summary(km1.fit)


km2.fit<-survfit(Surv(psdf$ttr, psdf$relapse) ~ grp, data=psdf)
km2.fit
summary(km2.fit)

survdiff(Surv(psdf$ttr, psdf$relapse) ~ grp, data=psdf)
# p-val 0.005

# use default settings
ggsurvplot(km2.fit,
          conf.int = TRUE,
          break.x.by=7,
          ggtheme = theme_bw(),
          xlim = c(0, 180))

# other settings
plts1 <- ggsurvplot(km2.fit, data= psdf, conf.int=T, 
	xlab="Days", ylab="S(t)", 
	legend.labs=c("combination","patch"),
	xlim=c(0,180),
	legend="none",legend.title="", 
	surv.median.line="hv", surv.scale="percent", break.x.by=14,
	risk.table=T, 
	tables.height = 0.18,
 	tables.theme = theme_cleantable(),
 	cumcensor=F,
 	# ncensor.plot = T,  
 	font.y=12,
 	font.x=8,
 	font.tickslab=12,
 	risk.table.fontsize=5,
	palette = c("gray1", "#4f81bd"),
	pval=TRUE,
	pval.coord=c(140,1),
	ggtheme = theme_gray()
	)
	
plts1	


# check settings for "fun" to plot H(t), F(t)



########################################################
# Example 3 Cox model
# Now, let's check how other factors contribute to relapse

head(psdf)
hist(psdf$age)
hist(psdf$longestNoSmoke)
table(psdf$priorAttempts)

# let's check all of it
cmod1<-coxph(Surv(ttr, relapse)~ grp + I(yearsSmoking>20) + levelSmoking + I(priorAttempts>1) + longestNoSmoke + age + I(employment=="ft"), data= psdf)
cmod1

summary(cmod1)
AIC(cmod1)
logLik(cmod1)

# stratified by prior attempts 
cmod2<-coxph(Surv(ttr, relapse)~ grp + I(yearsSmoking>20) +  longestNoSmoke + age + I(employment=="ft") + strata(priorAttempts > 1), data= psdf)
cmod2
summary(cmod2) 

# concordance is higher, so using concordance as the criterium, prior attempts is better as a stratification attribute than as a covariate, what does it mean?

AIC(cmod2)
logLik(cmod2)

anova(cmod2,cmod1)
# error, why?

# which factors matter?

# now only the factors that matter
cmod0<-coxph(Surv(ttr, relapse)~ grp + age + I(employment=="ft") + strata(priorAttempts > 1), data= psdf)
cmod0

summary(cmod0)
AIC(cmod0)
anova(cmod0,cmod2)
# what is anova saying?




########################################################
# Example of a multistate model, flu outcomes

library(mstate)

flu<-read.csv("fluH7N9_China_2013.csv", header=T)
dim(flu)
head(flu)

# many unknowns, so let's add censoring after x days from the last known observation if outcome is missing (what should x be? 1? 30?)
xdays<-1 

flu$start<-as.Date(flu$date_of_onset, format="%m/%d/%Y")

flu<-flu[!is.na(flu$start),]

flu$end<-as.Date(flu$date_of_outcome, format="%m/%d/%Y")
flu$hosp<-as.Date(flu$date_of_hospitalisation, format="%m/%d/%Y")

flu$age<-as.numeric(flu$age)
flu$mf<-car::recode(flu$gender, "'m' = 0;'f' = 1;else = NA;")
flu$last<-pmax(flu$start, flu$hosp, flu$end, na.rm=T)

fstates <- c("Sick", "Healty", "Death")
tmat1 <- transMat(x <- list(c(2,3), c(),c()), names <- fstates)
tmat1

# we try to build a df that has an entry for each state transition
# "from" & "to" are state numbers from fstates
# think of it as a list of edges of the state machine, each edge describes the from node and to node, and times we entered the "from" state and time we exited the "from state transiting to to state.  
fludf<-data.frame(
   id=flu$case_id,
   gender=flu$mf,
   age=flu$age,
   from=1,
   to=car::recode(flu$outcome, "'Death' = 3;'Recover' = 2;else = 'cens'"),
   trans=car::recode(flu$outcome, "'Death' = 2;'Recover' = 1;else = NA;"))

# "entry" &  "exit" are times associated with the transition
# transition numbers are from the matrix tmat1
fludf$entry<-0
fludf$exit<-as.integer(flu$end-flu$start)
fludf$status<-1

# let's add censored observations
head(fludf)
# censored if there is no transition to assign
fludf$status[is.na(fludf$trans)]<-0  

# lots of NAs, so we will add some endpoint to the analysis (for the sake of this exercise)
# e.g., 30 days since the last known information
xdays <- 30
fludf$exit[is.na(fludf$trans)]<-as.numeric(flu$last+xdays-flu$start)[is.na(fludf$trans)]
fludf$trans[is.na(fludf$trans)]<-1
head(fludf)


fludf[is.na(fludf$exit),]

flu[is.na(fludf$exit),]

# still 3 bad records, we can delete them, also for the sake of this analysis
# but you can choose what to do
head(fludf)
fludf<-fludf[!is.na(fludf$exit),]
#fludf$exit[is.na(fludf$exit)]<-as.numeric(flu$last+1-flu$start)[is.na(fludf$exit)]



# estimate the empirical transition matrix (use etm)
tmat.km <- matrix(FALSE, ncol=3, nrow=3)
dimnames(tmat.km) <- list(c("1", "2","3"), c("1", "2", "3"))
tmat.km[1, 2] <- tmat.km[1, 3] <- TRUE
tmat.km

etm(fludf, state.names=c("1","2", "3"), tmat.km, "cens", s = 0,t="last")


#----------------------------------------------------
# cumulative incidence

require(cmprsk)
flu.cif <- cuminc(fludf$exit, fludf$to, cencode = "cens")

plot(flu.cif)

#----------------------------------------------------
# let's fit the coxph model to evaluate what increases hazard 
# for all transitions

head(fludf)

# create a matrix for multi-state
# add censoring for competing events (I mentioned in the lecture that we have to do it, an event that took place appears as censoring to events that did not take place )
#fludf.c<-fludf[fludf$to != "cens",]
fludf.c<-fludf

fludf.c$status<-0
fludf.c$to<-car::recode(fludf.c$to, "3 = 2;2 = 3;else = NA;")
fludf.c$trans<-car::recode(fludf.c$trans, "2 = 1;1 = 2;else = NA;")

msflu<-rbind(fludf,fludf.c)
dim(msflu)
head(msflu)
tail(msflu)

#etm(msflu, state.names=c("1","2", "3"), tmat.km, "cens", s = 0,t="last")


c1 <- coxph(Surv(entry, exit, status) ~ strata(trans), data= msflu, method = "breslow")
summary(c1)

msf1 <- msfit(c1, trans = tmat1)

# probtrans calculates transition probabilities, prediction from day 0
tp1 <- probtrans(msf1, predt = 0)


plot(tp1, from = 1,  ord = c(1,2,3),type= "filled",cols = c("slategray3", "#4f81bd", "gray80"), xlim=c(0,60),lwd= 2, xlab = "Days Since Sickness", ylab = "Predicted Probabilities", cex.lab = 1.25, legend = c("Sickness", "Recovery", "Death"), main= "Predicted Proportions Over Time")


#-------------------------------------------
# now let's add the transition specific covariates, 
# but their impact will be different 
# for each transition (or should be)

head(msflu)

msflu$age.1<-msflu$age*I(msflu$trans==1)
msflu$age.2<-msflu$age*I(msflu$trans==2)

msflu$gender.1<-msflu$gender*I(msflu$trans==1)
msflu$gender.2<-msflu$gender*I(msflu$trans==2)


head(msflu)

c2 <- coxph(Surv(entry, exit, status) ~ strata(trans)+age.1+age.2+gender.1+gender.2, data= msflu, method = "breslow")

summary(c2)

# can you interpret the results?

# now let's calculate the empirical transition matrix for specific covariates
# pick the age
msfit2 <- msfit(c2, trans = tmat1, newdata=data.frame(gender.1=0,age.1=c(30,0),gender.2=0,age.2=c(0,30), strata=c(1,2)))

# probtrans calculates transition probabilities, prediction from day 0
tp2 <- probtrans(msfit2, predt = 0, variance=T)

plot(tp2, from = 1,  ord = c(1,2,3),type= "filled",cols = c("slategray3", "#4f81bd", "gray80"), xlim=c(0,60),lwd= 2, xlab = "Days Since Sickness", ylab = "Predicted Probabilities", cex.lab = 1.25, legend = c("Sickness", "Recovery", "Death"), main= "Predicted Proportions Over Time")


# 1. can you plot the expected probability of recovery as a function of time for men and women (select the age), all in one plot


plot(supsmu(tp2[[1]]$time,tp2[[1]]$pstate2), type="l", xlab="Day", ylab="Probability", col="blue", ylim=c(0,1), xlim=c(0,60))

lines(supsmu(tp2[[1]]$time,tp2[[1]]$pstate3), type="l", xlab="Day", ylab="Probability", col="red")


# 2. how would you add hospitalization as another state? could you repeat the analysis, with plotting the probability of hospitalization?



#-------------------------------------------
