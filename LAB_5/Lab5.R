# Uruchom w katalogu LAB_5. install.packages(c('glmnet','nnet','lmtest'))
library(glmnet); library(nnet); library(lmtest)
rows <- data.frame()
for (s in c('raw','scaled')) {
  tr <- read.csv(paste0(s,'_train.csv')); te <- read.csv(paste0(s,'_test.csv'))
  x <- as.matrix(subset(tr,select=-target)); z <- as.matrix(subset(te,select=-target)); y <- tr$target
  linear <- lm(target~.,data=tr)
  ridge <- glmnet(x,y,alpha=0,lambda=1/nrow(x),standardize=FALSE)
  lasso <- glmnet(x,y,alpha=1,lambda=.1,standardize=FALSE)
  set.seed(42)
  # Skalowanie targetu dla stabilności optymalizacji nnet; odwracamy przy predykcji.
  mu <- mean(y); sig <- sd(y)
  net <- nnet(x,(y-mu)/sig,size=32,linout=TRUE,maxit=500,trace=FALSE,MaxNWts=10000)
  predictions <- list(Linear=predict(linear,te),Ridge=as.vector(predict(ridge,z)),Lasso=as.vector(predict(lasso,z)),MLP=as.vector(predict(net,z))*sig+mu)
  for (name in names(predictions)) {
    e <- te$target-predictions[[name]]
    rows <- rbind(rows,data.frame(scale=s,model=name,R2=1-sum(e^2)/sum((te$target-mean(te$target))^2),MSE=mean(e^2),MAE=mean(abs(e))))
  }
  if(s=='scaled') print(coef(ridge))
  if(s=='raw') {print(shapiro.test(residuals(linear))); print(dwtest(linear)); png('R_residuals.png'); par(mfrow=c(1,2)); hist(residuals(linear)); qqnorm(residuals(linear)); qqline(residuals(linear)); dev.off()}
}
print(rows); write.csv(rows,'results_R.csv',row.names=FALSE)
