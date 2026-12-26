#_____________________________Class Distribution Functions_________________________
#1) Define Class
#2) MME Functions
#3) MLE Functions
#__________________________________________________________________________________
setClass(
  Class = "Distribution",
  slots = list())

setClass(
  Class = "Poisson", 
  slots = c(mean = "numeric"),
  contains = "Distribution")

setClass(
  Class = "NegBin",
  slots = c(r = "numeric", p = "numeric"),
  contains = "Distribution")

setClass(
  Class = "lnorm",
  slots = c(threshold = "numeric", meanlog = "numeric", sdlog = "numeric"),
  contains = "Distribution")

setClass(
  Class = "RTPareto",
  slots = c(threshold = "numeric", PML = "numeric", alpha = "numeric"),
  contains = "Distribution")

setClass(
  Class = "GPareto",
  slots = c(threshold = "numeric", ksi = "numeric", sigma = "numeric"),
  contains = "Distribution")

setClass(
  Class = "Weibull",
  slots = c(threshold = "numeric", shape = "numeric", scale = "numeric"),
  contains = "Distribution")

setClass(
  Class = "Custom",
  slots = c(fit = "matrix"))

# TC compatibility: the TC supplementation scripts call the constructors with
# positional arguments, e.g. new("Poisson", mean) or new("NegBin", r, p), as the
# internal DistributionS4 package allowed. Unnamed arguments are matched to the
# slots in their declaration order (assumption: the real package is not
# available to check it). Named arguments still work as in the multiline tool.
.tc_positional_init <- function(.Object, ...) {
  a <- list(...)
  if (length(a) > 0) {
    nm <- names(a); if (is.null(nm)) nm <- rep("", length(a))
    sl <- names(getSlots(class(.Object)))
    free <- setdiff(sl, nm[nm != ""])
    idx <- which(nm == "")
    if (length(idx) > length(free)) stop("Too many arguments for class ", class(.Object))
    nm[idx] <- free[seq_along(idx)]
    for (k in seq_along(a)) {
      v <- a[[k]]
      if (is.numeric(v) && !is.matrix(v)) v <- unname(v)
      if (nm[k] == "fit" && !is.matrix(v)) v <- as.matrix(v)
      methods::slot(.Object, nm[k]) <- v
    }
  }
  .Object
}
for (.cl in c("Poisson", "NegBin", "lnorm", "RTPareto", "GPareto", "Weibull", "Custom")) {
  setMethod("initialize", .cl, .tc_positional_init)
}
rm(.cl)

qpareto <- function (p, scale, shape, lower.tail = TRUE, log.p = FALSE){
  if (!is.logical(lower.tail) || length(lower.tail) != 1) 
    stop("bad input for argument 'lower.tail'")
  if (!is.logical(log.p) || length(log.p) != 1) 
    stop("bad input for argument 'log.p'")
  if (lower.tail) {
    if (log.p) {
      ln.p <- p
      ans <- scale/(-expm1(ln.p))^(1/shape)
      ans[ln.p > 0] <- NaN
    }
    else {
      ans <- scale/exp(log1p(-p) * (1/shape))
      ans[p < 0] <- NaN
      ans[p == 0] <- scale
      ans[p == 1] <- Inf
      ans[p > 1] <- NaN
    }
  }
  else {
    if (log.p) {
      ln.p <- p
      ans <- scale/exp(ln.p)^(1/shape)
      ans[ln.p > 0] <- NaN
      ans
    }
    else {
      ans <- scale/p^(1/shape)
      ans[p < 0] <- NaN
      ans[p == 0] <- Inf
      ans[p == 1] <- scale
      ans[p > 1] <- NaN
    }
  }
  ans[shape <= 0 | scale <= 0] <- NaN
  return(ans)
}

qgpd <- function (p, loc, scale, shape, lower.tail = TRUE, log.p = FALSE){
  if (!is.logical(lower.tail) || length(lower.tail) != 1) 
    stop("bad input for argument 'lower.tail'")
  if (!is.logical(log.arg <- log.p) || length(log.p) != 1) 
    stop("bad input for argument 'log.p'")
  rm(log.p)
  if (lower.tail) {
    if (log.arg) 
      p <- exp(p)
  }
  else {
    p <- if (log.arg) 
      -expm1(p)
    else 1 - p
  }
  use.n <- max(length(p), length(loc), length(scale), 
               length(shape))
  ans <- numeric(use.n)
  if (length(shape) != use.n) 
    shape <- rep_len(shape, use.n)
  if (length(loc) != use.n) 
    loc <- rep_len(loc, use.n)
  if (length(scale) != use.n) 
    scale <- rep_len(scale, use.n)
  if (length(p) != use.n) 
    p <- rep_len(p, use.n)
  scase <- abs(shape) < sqrt(.Machine$double.eps)
  nscase <- sum(scase)
  if (use.n - nscase) {
    ans[!scase] <- loc[!scase] + scale[!scase] * ((1 - p[!scase])^(-shape[!scase]) - 1)/shape[!scase]
  }
  if (nscase) {
    ans[scase] <- loc[scase] - scale[scase] * log1p(-p[scase])
  }
  ans[p < 0] <- NaN
  ans[p > 1] <- NaN
  ans[(p == 0)] <- loc[p == 0]
  ans[(p == 1) & (shape >= 0)] <- Inf
  ind5 <- (p == 1) & (shape < 0)
  ans[ind5] <- loc[ind5] - scale[ind5]/shape[ind5]
  ans[scale <= 0] <- NaN
  return(ans)
}

get.mean <- function(distribution) {
  if(class(distribution)[1]=="Custom"){
    slots <- slotNames(distribution)
    slot_values <- sapply(slots, function(x) slot(distribution, x))
    params <- data.frame(slot_values, stringsAsFactors = FALSE)
    n <- floor(nrow(params) / 2)
    percent <- params[1:n, 1]
    decumul <- c(percent[1], diff(percent))
    value <- params[(n+1):nrow(params), 1]
    mean <- sum(decumul * value)
  }else{
    slots <- slotNames(distribution)
    slot_values <- sapply(slots, function(x) slot(distribution, x))
    params <- data.frame(t(slot_values), stringsAsFactors = FALSE)
    switch(class(distribution)[1],
           lnorm = {
             mean <- params$threshold + exp(params$meanlog + 1/2 * (params$sdlog^2))},
           Weibull = {
             mean <- params$threshold + params$scale * gamma(1 + 1 / params$shape)},
           NegBin = {
             mean <- params$r*(1-params$p)/params$p},
           Poisson = {
             mean <- params$mean},
           RTPareto = {
             alpha <- params$alpha
             if (params$alpha == 1){
               mean <- (params$alpha*params$threshold^params$alpha)/(1-(params$threshold/params$PML)^params$alpha)*log(params$PML/params$threshold)
             }
             else if (params$alpha != 1){
               mean <- (params$alpha * params$threshold / (params$alpha - 1))*(1 - (params$threshold / params$PML)^(params$alpha - 1))/(1 - (params$threshold / params$PML)^(params$alpha))
             }},
           GPareto = {
             mean <- params$threshold + params$sigma / (1 - params$ksi)},
           stop("Distribution non support?e"))
  }
  return(mean)
}

get.var <- function(distribution) {
  if(class(distribution)[1]=="Custom"){
    slots <- slotNames(distribution)
    slot_values <- sapply(slots, function(x) slot(distribution, x))
    params <- data.frame(slot_values, stringsAsFactors = FALSE)
    n <- floor(nrow(params) / 2)
    percent <- params[1:n, 1]
    decumul <- c(percent[1], diff(percent))
    value <- params[(n+1):nrow(params), 1]
    mean <- sum(decumul * value)
    variance <- sum(decumul * (value - mean)^2)
  }else{
    slots <- slotNames(distribution)
    slot_values <- sapply(slots, function(x) slot(distribution, x))
    params <- data.frame(t(slot_values), stringsAsFactors = FALSE)
    switch(class(distribution)[1],
           lnorm = {
             variance <- (exp(params$sdlog^2) - 1) * exp(2 * params$meanlog + params$sdlog^2)},
           Weibull = {
             shape <- params$shape
             scale <- params$scale
             mean_term <- gamma(1 + 1 / shape)
             variance <- scale^2 * (gamma(1 + 2 / shape) - mean_term^2)},
           NegBin = {
             r <- params$sr
             prob <- params$p
             variance <- r * (1 - prob) / prob^2},
           Poisson = {variance <- params$mean},
           RTPareto = {
             alpha <- 
               t <- params$threshold
             T <- params$PML
             if (params$alpha == 1) {
               variance <- params$threshold/(1-params$threshold/params$PML)*log(params$PML/params$threshold) - get.mean(distribution)^2
             }
             else if(params$alpha != 1){
               variance <- params$alpha * params$threshold^2*(1-(params$threshold/params$PML)^(params$alpha-2))/((params$alpha -2)*(1-(params$threshold/params$PML)^params$alpha))-get.mean(distribution)^2
             }},
           GPareto = {
             sigma <- params$sigma
             ksi <- params$ksi
             #if (ksi >= 0.5) {
             #stop("ksi should be lower than 0.5")}
             variance <- (sigma^2) / ((1 - ksi)^2 * (1 - 2 * ksi))
           },
           stop("Distribution not defined"))
  }
  return(variance)
}

get.quantile <- function(distribution) {
  if (class(distribution)[1] == "Custom") {
    function(prob) {
      slots <- slotNames(distribution)
      slot_values <- sapply(slots, function(x) slot(distribution, x))
      params <- data.frame(slot_values, stringsAsFactors = FALSE)
      return.value <- rep(NaN, length(prob))
      n <- floor(nrow(params) / 2)
      percent <- params[1:n, 1]
      value <- params[(n+1):nrow(params), 1]
      pos <- prob >= 0 & prob <= 1
      if (sum(pos) != length(prob)) {
        warning("In get.quantile(Custom) : NaNs produced")
      }
      else {
      }
      return.value[pos] <- approx(x = percent, y = value, xout = prob[pos], 
                                  method = "linear")$y
      return(return.value)
    }
  } else if (class(distribution)[1] == "GPareto") {
    function(prob) {
      u <- distribution@threshold
      sigma <- distribution@sigma
      ksi <- distribution@ksi
      if (ksi == 0) {
        return.value <- -sigma * log(1 - prob) + u
      } else {
        return.value <- qgpd(prob, loc = u, scale = sigma, shape = ksi)
      }
      return(return.value)
    }
  } else if (class(distribution)[1] == "lnorm") {
    function(prob) {
      threshold <- distribution@threshold
      meanlog <- distribution@meanlog
      sdlog <- distribution@sdlog
      return.value <- threshold + qlnorm(prob, meanlog = meanlog, sdlog = sdlog)
      return(return.value)
    }
  } else if (class(distribution)[1] == "NegBin") {
    function(prob) {
      r <- distribution@r
      p <- distribution@p
      return.value <- qnbinom(prob, size = r, prob = p)
      return(return.value)
    }
  } else if (class(distribution)[1] == "Pareto") {
    function(prob) {
      u <- distribution@threshold
      alpha <- distribution@alpha
      return.value <- u * (1 - prob)^(-1 / alpha)
      return(return.value)
    }
  } else if (class(distribution)[1] == "Poisson") {
    function(prob) {
      lambda <- distribution@mean
      return.value <- qpois(prob, lambda = lambda)
      return(return.value)
    }
  } else if (class(distribution)[1] == "RTPareto") {
    function(prob) {
      return.value <- rep(NaN, length(prob))
      pos <- prob >= 0 & prob <= 1
      if (sum(pos) != length(prob)) 
        warning("In get.quantile(RTPareto) : NaNs produced")
      return.value[pos] <- distribution@threshold * (1 - prob[pos] * (1 - (distribution@threshold/distribution@PML)^distribution@alpha))^(-1/distribution@alpha)
      return(return.value)
    }
  } else if (class(distribution)[1] == "Weibull") {
    function(prob) {
      threshold <- distribution@threshold
      shape <- distribution@shape
      scale <- distribution@scale
      return.value <- qweibull(prob, shape = shape, scale = scale) + threshold
      return(return.value)
    }
  } else {
    stop("Not supported distribution")
  }
}

get.parameter <- function(distribution){
  slots <- slotNames(distribution)
  slot_values <- sapply(slots, function(x) slot(distribution, x))
  params <- data.frame(t(slot_values), stringsAsFactors = FALSE)
  colnames(params) <- slots
  params$Distribution <- class(distribution)[1]
  params <- params[c("Distribution", slots)]
  return(params)
}

get.cdf <- function(distribution) {
  if (class(distribution)[1] == "Custom") {
    slots <- slotNames(distribution)
    slot_values <- sapply(slots, function(x) slot(distribution, x))
    params <- data.frame(slot_values, stringsAsFactors = FALSE)
    n_row <- floor(nrow(params) / 2)
    percent <- params[1:n_row, 1]
    value <- params[(n_row+1):nrow(params), 1]
    function(x) {
      return(approxfun(value, percent, method = "linear")(x))
    }
  }else{
    slots <- slotNames(distribution)
    slot_values <- sapply(slots, function(x) slot(distribution, x))
    params <- data.frame(t(slot_values), stringsAsFactors = FALSE)
    distrib_class <- class(distribution)[1]
    switch(distrib_class,
           GPareto = {
             function(x){
               u <- params$threshold
               sigma <- params$sigma
               ksi <- params$ksi
               if (ksi == 0) {
                 return(1 - exp(-(x - u) / sigma))
               } else {
                 return(1 - (1 + ksi * (x - u) / sigma)^(-1 / ksi))
               }
             }
           }, 
           lnorm = {
             function(x) {
               threshold <- params$threshold
               meanlog <- params$meanlog
               sdlog <- params$sdlog
               return(plnorm(x - threshold, meanlog = meanlog, sdlog = sdlog))
             }
           },
           NegBin = {
             function(x) {
               r <- params$r
               p <- params$p
               return(pnbinom(x, size = r, prob = p))
             }
           },
           Pareto = {
             function(x) {
               u <- params$threshold
               alpha <- params$alpha
               if (x < u) {
                 return(0)
               } else {
                 return(1 - (u / x)^alpha)
               }
             }
           },
           Poisson = {
             function(x) {
               lambda <- params$mean
               return(ppois(x, lambda = lambda))
             }
           },
           RTPareto = {
             function(x) {
               u <- params$threshold
               PML <- params$PML
               alpha <- params$alpha
               return.value <- sapply(x, function(xi) {
                 if (xi <= u) {
                   return(0)
                 } else if (xi < PML) {
                   return((1 - (u / xi)^alpha) / (1 - (u / PML)^alpha))
                 } else {
                   return(1)
                 }
               })
               return(return.value)
             }
           },
           Weibull = {
             function(x) {
               threshold <- params$threshold
               shape <- params$shape
               scale <- params$scale
               return(pweibull(x - threshold, shape = shape, scale = scale))
             }
           },
           stop("Distribution not defined")
    )
  }
}

get.L.fct <- function(distribution, data, weight =1) {
  slots <- slotNames(distribution)
  slot_values <- sapply(slots, function(x) slot(distribution, x))
  params <- data.frame(t(slot_values), stringsAsFactors = FALSE)
  switch(class(distribution)[1],
         lnorm = {
           logx_m_thres <- log(data - params$threshold)
           return(sum(weight * (-log(params$sdlog * sqrt(2 * pi)) - logx_m_thres - 
                                  (1/(2 * params$sdlog^2)) * (logx_m_thres - params$meanlog)^2)))},
         Weibull ={
           return(sum(weight * (log(params$shape) - params$shape * log(params$scale) + (params$shape - 
                                                                                          1) * log(data - params$threshold) - params$scale^(-params$shape) * (data - params$threshold)^params$shape)))},
         RTPareto = {
           return(sum(weight * (log(params$alpha * params$threshold^params$alpha/(1 - (params$threshold/params$PML)^params$alpha)) - 
                                  (params$alpha + 1) * log(data))))},
         GPareto = {
           return(sum(params$weight * (-log(params$sigma) - (1 + 1/params$ksi) * log(1 + params$ksi * 
                                                                                       (data - params$threshold)/params$sigma))))},
         stop("Distribution not defined"))
}

get.min.RP <- function(distribution){
  slots <- slotNames(distribution)
  slot_values <- sapply(slots, function(x) slot(distribution, x))
  params <- data.frame(t(slot_values), stringsAsFactors = FALSE)
  switch(class(distribution)[1],
         NegBin = {
           size <- params$r
           prob <- params$p
           return(1/(1-prob^size))
         },
         Poisson = {
           lambda <- params$mean
           return(1/(1-exp(-lambda)))
         },
         stop("Distribution not defined"))
}

get.OEP.fct <- function(FreqDistr, SevDistr) {
  function(x) {
    quantile_function <- get.quantile(SevDistr)
    inv_fmgf_function <- get.Inv.fmgf(FreqDistr)
    
    result <- quantile_function(inv_fmgf_function(1 - 1 / x))
    return(result)
  }
}

get.Inv.fmgf <- function(distribution) {
  slots <- slotNames(distribution)
  slot_values <- sapply(slots, function(x) slot(distribution, x))
  params <- data.frame(t(slot_values), stringsAsFactors = FALSE)
  if (class(distribution)[1] == "NegBin") {
    function(prob) {
      p <- params$p
      r <- params$r
      return.value <- (prob^(1 / r) - p) / ((1 - p) * prob^(1 / r))
      return(return.value)
    }
  } else if (class(distribution)[1] == "Poisson") {
    function(prob) {
      lambda <- params$mean
      return.value <- 1 + log(prob) / lambda
      return(return.value)
    }
  } else {
    stop("Distribution not defined")
  }
}

get.OEP.table <- function(FreqDistr, SevDistr, RP = NULL, amount = NULL, nan.rm = TRUE) {
  if (!is.null(amount)) {
    RP_function <- get.RP.fct(FreqDistr, SevDistr)
    return_periods <- sapply(amount, RP_function)
    OEP_table <- data.frame(Return.Period = return_periods, OEP.amount = amount)
    if (nan.rm) {
      OEP_table <- OEP_table[!is.na(OEP_table$Return.Period), ]
    }
    if (nrow(OEP_table) < length(amount)){
      x <- OEP_table[nrow(OEP_table),1]
      dim <- nrow(OEP_table)
      OEP_table[dim:length(amount), 1] <- x
      OEP_table[dim:length(amount), 2] <- amount[dim : length(amount)]
    }
  } else if (!is.null(RP)) {
    OEP_function <- get.OEP.fct(FreqDistr, SevDistr)
    OEP_amounts <- sapply(RP, OEP_function)
    OEP_table <- data.frame(Return.Period = RP, OEP.amount = OEP_amounts)
    if (nan.rm) {
      OEP_table <- OEP_table[!is.na(OEP_table$OEP.amount), ]
    }
  } else {
    stop("Either 'RP' or 'amount' must be provided.")
  }
  return(OEP_table)
}

get.RP.fct <- function(FreqDistr, SevDistr) {
  function(x) {
    cdf_function <- get.cdf(SevDistr)
    fmgf_function <- get.fmgf(FreqDistr)
    return(1 / (1 - fmgf_function(cdf_function(x))))
  }
}

get.fmgf <- function(distribution) {
  slots <- slotNames(distribution)
  slot_values <- sapply(slots, function(x) slot(distribution, x))
  params <- data.frame(t(slot_values), stringsAsFactors = FALSE)
  if (class(distribution)[1] == "NegBin") {
    function(t) {
      p <- params$p
      r <- params$r
      return.value <- (p / (1 - (1 - p) * t))^r
      return(return.value)
    }
  } else if (class(distribution)[1] == "Poisson") {
    function(t) {
      lambda <- params$mean
      return.value <- exp(lambda * (t - 1))
      return(return.value)
    }
  } else {
    stop("Distribution not defined")
  }
}

get.simulated.losses <- function(n, FreqDistr, SevDistr, max.freq = NULL, max.sev = NULL, as.list = TRUE) {
  losses <- vector("list", n)
  
  # Generate the number of losses for a year
  if (class(FreqDistr)[1] == "Poisson") {
    num_losses <- rpois(n, lambda = FreqDistr@mean)
  } else if (class(FreqDistr) == "NegBin") {
    num_losses <- rnbinom(n, size = FreqDistr@r, prob = FreqDistr@p)
  } else {
    stop("Unsupported frequency distribution")
  }
  
  if (!is.null(max.freq)) {
    num_losses <- min(num_losses[i], max.freq)
  }
  
  # Generate the amount of losses for the same year
  for (i in 1:n){  
    if (num_losses[i] == 0){
      loss_amounts <- 0
    }else{
      class_sev <- class(SevDistr)[1]
      switch(class_sev,
             Pareto = {
               loss_amounts <- rpareto(num_losses[i], scale = SevDistr@scale, shape = SevDistr@shape)
             },
             lnorm = {
               loss_amounts <- rlnorm(num_losses[i], meanlog = SevDistr@meanlog, sdlog = SevDistr@sdlog) + SevDistr@threshold
             },
             Weibull = {
               loss_amounts <- rweibull(num_losses[i], shape = SevDistr@shape, scale = SevDistr@scale) + SevDistr@threshold
             }, 
             GPareto = {
               ksi <- SevDistr@ksi
               sigma <- SevDistr@sigma
               u <- SevDistr@threshold
               if (ksi == 0) {
                 loss_amounts <- u - sigma * log(runif(num_losses[i]))
               } else {
                 loss_amounts <- u + (sigma / ksi) * ((1 - runif(num_losses[i]))^(-ksi) - 1)
               }
             },
             RTPareto = {
               u <- SevDistr@threshold
               PML <- SevDistr@PML
               alpha <- SevDistr@alpha
               loss_amounts <- u / (1 - runif(num_losses[i]) * (1 - (u / PML)^alpha))^(1 / alpha)
               loss_amounts[u <= 0 ||alpha <= 0] <- NaN
             },
             Custom = {
               slots <- slotNames(SevDistr)
               slot_values <- sapply(slots, function(x) slot(SevDistr, x))
               params <- data.frame(slot_values, stringsAsFactors = FALSE)
               n_row <- floor(nrow(params) / 2)
               percent <- params[1:n_row, 1]
               value <- params[(n_row+1):nrow(params), 1]
               distr <- approxfun(percent, value)
               loss_amounts <- distr(runif(num_losses[i]))
             },
             {
               stop("Unsupported severity distribution")
             }
      )
    }
    if (!is.null(max.sev)) {
      loss_amounts <- pmin(loss_amounts, max.sev)
    }
    losses[[i]] <- as.numeric(loss_amounts)
  }
  
  if (as.list) {
    return(losses)
  } else {
    loss_matrix <- do.call(rbind, lapply(1:n, function(i) {
      data.frame(amount = losses[[i]], year = i)
    }))
    return(loss_matrix)
  }
}

get.simulated.OEP.AEP <- function(n, FreqDistr, SevDistr, RP, bOEP = TRUE, bAEP = TRUE, Cap = Inf) {
  claims <- get.simulated.losses(n, FreqDistr, SevDistr, max.sev = Cap, as.list = FALSE)
  sum_claims <- tapply(claims$amount, claims$year, sum)
  RP <- sort(RP.hist, decreasing = FALSE)
  
  OEP <- as.data.frame(quantile(claims$amount, probs = 1-1/RP))[,1]
  AEP <- as.data.frame(quantile(sum_claims, probs = 1-1/RP))[,1]
  
  OEP[is.nan(OEP)] <- 0
  AEP[is.nan(AEP)] <- 0
  
  result <- matrix(NA, nrow = length(RP), ncol = 3)
  colnames(result) <- c("RP", "OEP", "AEP")
  result[, "RP"] <- RP
  if (bOEP){
    result[, "OEP"] <- OEP
  }else{
    result <- subset(result, select = -OEP)
  }
  if (bAEP){
    result[, "AEP"] <- AEP
  }else{
    result <- subset(result, select = -AEP)
  }
  return(result)
}

read.distr <- function(path, sep, dec) {
  input.table <- read.table(path, sep = sep, dec = dec, header = TRUE)
  
  if (!"Distribution" %in% colnames(input.table)) {
    stop("The column 'Distribution' is not in the file")
  }
  
  distribution_type <- as.character(input.table$Distribution[1])
  
  distr.list <- switch(distribution_type,
                       "Poisson" = new("Poisson", mean = input.table[1, grep("mean|lambda|Mean|Lambda", names(input.table), value = TRUE)[1]]),
                       "Weibull" = new("Weibull", threshold = input.table[1, grep("threshold|Position", names(input.table), value = TRUE)[1]], shape = input.table[1, grep("shape|Shape", names(input.table), value = TRUE)[1]], scale = input.table[1, grep("Scale|scale", names(input.table), value = TRUE)[1]]),
                       "Binomiale Negative" = new("NegBin", r = input.table[1, 2], p = input.table[1, 3]),
                       "Negative Binomial" = new("NegBin", r = input.table[1, 4], p = input.table[1, 5]),
                       "Lognormale" = new("lnorm", threshold = input.table[1, grep("threshold|Position", names(input.table), value = TRUE)[1]], meanlog = input.table[1, grep("meanlog|Meanlog", names(input.table), value = TRUE)[1]], sdlog = input.table[1, grep("sdlog|Sdlog", names(input.table), value = TRUE)[1]]),
                       "Pareto Right Truncated" = new("RTPareto", threshold = input.table[1, 2], PML = input.table[1, 3], alpha = input.table[1, 4]),
                       "Truncated Pareto" = new("RTPareto", threshold = input.table[1, 4], PML = input.table[1, 3], alpha = input.table[1, 2]),
                       "Generalized Pareto" = new("GPareto", threshold = input.table[1, 4], ksi = input.table[1, 3], sigma = input.table[1, 2]),
                       "Custom" = new("Custom", fit = as.data.frame(input.table[1:nrow(input.table), 2:ncol(input.table)])),
                       stop(paste("Unknown distribution", distribution_type))
  )
  
  return(distr.list)
}

#___________________Fit MME functions_________________
#1) lnorm
fit.MME.lnorm <- function (data, weight = rep(1, length(data)), threshold) {
  if (any(data <= threshold)) {
    stop("values must be bigger than threshold")
  }
  weight <- weight/sum(weight)
  distr.result <- list(method = "MME", distr = "lnorm", object = NULL)
  n <- length(data)
  w.mean <- sum(weight * data)
  w.var <- (n/(n - 1)) * sum(weight * (data - w.mean)^2)
  sdlog <- (log(1 + w.var/(w.mean - threshold)^2))^0.5
  meanlog <- log(w.mean - threshold) - sdlog^2/2
  if (sdlog == 0) {
    warning("variance estimated by fit.MME.lnorm is 0")
    return(distr.result)
  }
  tmp <- try(new("lnorm", threshold = threshold, meanlog = meanlog, 
                 sdlog = sdlog), silent = TRUE)
  if (class(tmp) == "try-error") {
    warning("Error in \"lnorm\" inspector")
    return(distr.result)
  }
  else {
    distr.result$iter <- 0
    distr.result$error <- 0
    distr.result$object <- tmp
  }
  return(distr.result)
}

#2) Weibull
fit.MME.Weibull <- function (data, weight = rep(1, length(data)), threshold) {
  if (any(data <= threshold)) 
    stop("values must be bigger than threshold")
  weight <- weight/sum(weight)
  distr.result <- list(method = "MME", distr = "Weibull", object = NULL)
  n <- length(data)
  w.mean <- sum(weight * data)
  w.var <- (n/(n - 1)) * sum(weight * (data - w.mean)^2)
  if ((w.mean - threshold) <= 0) {
    warning("Weighted mean - threshold <= 0 in fit.MME.Weibull")
    return(distr.result)
  }
  h <- function(shape) {
    (1 + w.var/(w.mean - threshold)^2) * (gamma(1 + 1/shape))^2 - 
      gamma(1 + 2/shape)
  }
  test.interval <- c(0.1, 10)
  if (sign(h(test.interval[1])) == sign(h(test.interval[2]))) {
    warning(paste("fit.MME.Weibull : values at end points of [", 
                  test.interval[1], ";", test.interval[2], "] not of opposite sign", 
                  sep = ""))
    return(distr.result)
  }
  optim.result <- uniroot(h, test.interval)
  distr.result$iter <- optim.result$iter
  distr.result$error <- optim.result$f.root
  if (abs(optim.result$f.root) < max(10^(-3), (threshold/10^6)) && 
      optim.result$estim.prec < 10^(-3)) {
    shape <- optim.result$root
    scale <- (w.mean - threshold)/gamma(1 + 1/shape)
    tmp <- try(new("Weibull", threshold = threshold, shape = shape, 
                   scale = scale), silent = TRUE)
    if (class(tmp) == "try-error") {
      warning("Error in Weibull inspector")
    }
    else {
      distr.result$object <- tmp
    }
  }
  return(distr.result)
}

#3) RTPareto
fit.MME.RTPareto <- function (data, weight = rep(1, length(data)), threshold, PML) {
  if (any(data <= threshold)) 
    stop("values must be bigger than threshold")
  weight <- weight/sum(weight)
  distr.result <- list(method = "MME", distr = "RTPareto", 
                       object = NULL)
  w.mean <- sum(data * weight)
  h <- function(alpha) {
    w.mean - (threshold/(1 - 1/alpha)) * ((1 - (threshold/PML)^(alpha - 
                                                                  1))/(1 - (threshold/PML)^alpha))
  }
  test.interval <- c(0.1, 10)
  if (sign(h(test.interval[1])) == sign(h(test.interval[2]))) {
    warning(paste("fit.MME.RTPareto : values at end points of [", 
                  test.interval[1], ";", test.interval[2], "] not of opposite sign", 
                  sep = ""))
    return(distr.result)
  }
  optim.result <- uniroot(h, test.interval)
  distr.result$iter <- optim.result$iter
  distr.result$error <- optim.result$f.root
  if (abs(optim.result$f.root) < max(10^(-3), (threshold/10^6)) && 
      optim.result$estim.prec < 10^(-3)) {
    alpha <- optim.result$root
    tmp <- try(new("RTPareto", threshold = threshold, PML = PML, 
                   alpha = alpha), silent = TRUE)
    if (class(tmp) == "try-error") {
      warning("Error in RTPareto inspector")
    }
    else {
      distr.result$object <- tmp
    }
  }
  else {
  }
  return(distr.result)
}

#4) GPareto
fit.MME.GPareto <- function (data, weight = rep(1, length(data)), threshold) {
  if (any(data <= threshold)) {
    stop("values must be bigger than threshold")
  }
  else {
  }
  weight <- weight/sum(weight)
  distr.result <- list(method = "MME", distr = "GPareto", object = NULL)
  n <- length(data)
  w.mean <- sum(weight * data)
  w.var <- (n/(n - 1)) * sum(weight * (data - w.mean)^2)
  ksi <- 1/2 * (1 - (w.mean - threshold)^2/w.var)
  sigma <- (w.mean - threshold)/2 * (1 + (w.mean - threshold)^2/w.var)
  if (abs(ksi) < 10^(-9)) 
    ksi <- 0
  tmp <- try(new("GPareto", threshold = threshold, ksi = ksi, 
                 sigma = sigma), silent = TRUE)
  if (class(tmp) == "try-error") {
    warning("Error in GPareto inspector")
  }
  else {
    distr.result$iter <- 0
    distr.result$error <- 0
    distr.result$object <- tmp
  }
  return(distr.result)
}

#___________________Fit MLE functions_________________
#1) lnorm
fit.MLE.lnorm <- function (data, weight = rep(1, length(data)), threshold) {
  if (any(data <= threshold)) {
    stop("values must be bigger than threshold")
  }
  weight <- weight/sum(weight)
  distr.result <- list(method = "MLE", distr = "lnorm", object = NULL)
  n <- length(data)
  logx_m_threshold <- log(data - threshold)
  meanlog <- sum(weight * logx_m_threshold)
  varlog <- (n/(n - 1L)) * sum(weight * (logx_m_threshold - 
                                           meanlog)^2)
  if (varlog == 0) {
    warning("The variance estimated by fit.MLE.lnorm is 0")
    return(distr.result)
  }
  tmp <- try(new("lnorm", threshold = threshold, meanlog = meanlog, 
                 sdlog = varlog^0.5), silent = TRUE)
  if (class(tmp) == "try-error") {
    warning("Error in lnorm inspector")
    return(distr.result)
  }
  else {
    distr.result$iter <- 0
    distr.result$error <- 0
    distr.result$object <- tmp
  }
  return(distr.result)
}

#2) Weibull
fit.MLE.Weibull <- function (data, weight = rep(1, length(data)), threshold) {
  if (any(data <= threshold)) 
    stop("values must be bigger than threshold")
  weight <- weight/sum(weight)
  distr.result <- list(method = "MLE", distr = "Weibull", object = NULL)
  x <- data - threshold
  h <- function(shape) {
    sum(weight * x^shape * log(x))/sum(weight * x^shape) - 
      1/shape - sum(weight * log(x))
  }
  test.interval <- c(0.05, 10)
  if (sign(h(test.interval[1])) == sign(h(test.interval[2]))) {
    warning(paste("fit.MME.Weibull : values at end points of [", 
                  test.interval[1], ";", test.interval[2], "] not of opposite sign", 
                  sep = ""))
    return(distr.result)
  }
  optim.result <- uniroot(h, test.interval)
  distr.result$iter <- optim.result$iter
  distr.result$error <- optim.result$f.root
  if (abs(optim.result$f.root) < 10^(-3)) {
    shape <- optim.result$root
    scale <- (sum(weight * x^shape))^(1/shape)
    tmp <- try(new("Weibull", threshold = threshold, shape = shape, 
                   scale = scale), silent = TRUE)
    if (class(tmp) == "try-error") {
      warning("Error in Weibull inspector")
    }
    else {
      distr.result$object <- tmp
    }
  }
  else {
  }
  return(distr.result)
}

#3) RTPareto
fit.MLE.RTPareto <- function (data, weight = rep(1, length(data)), threshold, PML) {
  if (any(data <= threshold)) 
    stop("values must be bigger than threshold")
  weight <- weight/sum(weight)
  distr.result <- list(method = "MLE", distr = "RTPareto", 
                       object = NULL)
  h <- function(alpha) {
    log(threshold) + alpha^(-1) + log(threshold/PML)/((threshold/PML)^(-1) - 
                                                        1) - sum(weight * log(data))
  }
  test.interval <- c(0.01, 10)
  if (sign(h(test.interval[1])) == sign(h(test.interval[2]))) {
    warning(paste("fit.MLE.RTPareto : values at end points of [", 
                  test.interval[1], ";", test.interval[2], "] not of opposite sign", 
                  sep = ""))
    return(distr.result)
  }
  optim.result <- uniroot(h, test.interval)
  distr.result$iter <- optim.result$iter
  distr.result$error <- optim.result$f.root
  if (abs(optim.result$f.root) < 10^(-3)) {
    alpha <- optim.result$root
    tmp <- try(new("RTPareto", threshold = threshold, PML = PML, 
                   alpha = alpha), silent = TRUE)
    if (class(tmp) == "try-error") {
      warning("Error in RTPareto inspector")
    }
    else {
      distr.result$object <- tmp
    }
  }
  else {
  }
  return(distr.result)
}

#4)GPareto
fit.MLE.GPareto <- function (data, weight = rep(1, length(data)), threshold) {
  if (any(data <= threshold)) {
    stop("values must be bigger than threshold")
  }
  distr.result <- list(method = "MLE", distr = "GPareto", object = NULL)
  mlogL <- function(p, weight, data, threshold) {
    p0 <- exp(p)
    return(sum(weight * (log(p0[2L])) + (1 + 1/p0[1L]) * 
                 log(1 + p0[1L] * (data - threshold)/p0[2L])))
  }
  tmp <- fit.MME.GPareto(data = data, weight = weight, threshold = threshold)
  if (is.null(tmp$object)) {
    init <- c(0.8, sum(data * weight)/sum(weight) - threshold)
  }
  else {
    if (tmp$object@ksi < 0) {
      init <- c(0.2, sum(data * weight)/sum(weight) - threshold)
    }
    else {
      init <- as.numeric(get.parameter(tmp$object)[c("ksi", "sigma")])
      #init <- data.frame(ksi = tmp$object@ksi, sigma = tmp$object@sigma)
    }
  }
  
  out <- tryCatch({
    optim.result <- nlm(mlogL, log(init), weight = weight, 
                        data = data, threshold = threshold, fscale = -1, iterlim = 1000)
  }, error = function(cond) {
    optim(log(init), mlogL, weight = weight, data = data, 
          threshold = threshold,  method = "L-BFGS-B")
  })
  if ("iterations" %in% names(out)) {
    optim.result <- out
  }
  else {
    optim.result <- list()
    optim.result$iterations <- out$counts[1]
    optim.result$estimate <- out$par
    optim.result$code <- 2
  }
  distr.result$iter <- optim.result$iterations
  distr.result$error <- NA
  if (optim.result$code <= 2) {
    ksi <- exp(optim.result$estimate[1L])
    if (abs(ksi) < 10^(-9)) {ksi <- 0}
    sigma <- exp(optim.result$estimate[2L])
    tmp <- try(new("GPareto", threshold = threshold, ksi = ksi, 
                   sigma = sigma), silent = TRUE)
    if (class(tmp) == "try-error") {
      warning("Error in GPareto inspector")
    }
    else {
      distr.result$object <- tmp
    }
  }
  return(distr.result)
}

# Write.Distr implementation
setGeneric("write.distr", function(object, file, type, sep, dec){
    standardGeneric("write.distr")
})

setGeneric("get.name", function(object, type){
  standardGeneric("get.name")
})

# TC compatibility: the TC scripts call get.name(x) without type and compare the
# result with class names ("NegBin", "Poisson", "lnorm", ...): default type "class".
setMethod("get.name", signature(object = "ANY", type = "missing"),
          function(object, type) get.name(object, type = "class"))

setGeneric("get.parameter", function(object, type){
  standardGeneric("get.parameter")
})

setGeneric("get.quantile", function(object){
  standardGeneric("get.quantile")
})

setGeneric("get.random.number", function(n, object){
  standardGeneric("get.random.number")
})

setMethod(
  "get.random.number",
  signature(n = "numeric", object = "Distribution"),
  function(n, object){
    quantile.f <- get.quantile(object)
    p <- runif(n, min = 0, max = 1)
    random.number <- quantile.f(p)
    return(random.number)
  }
)

setMethod(
  "get.random.number",
  signature(n = "numeric", object = "lnorm"),
  function(n, object){
    threshold <- object@threshold
    meanlog <- object@meanlog
    sdlog <- object@sdlog
    random.number <- threshold + rlnorm(n = n, meanlog = meanlog, 
                                        sdlog = sdlog)
    return(random.number) 
  }
)

setMethod(
  "get.random.number",
  signature(n = "numeric", object = "NegBin"),
  function(n, object){
    r <- object@r
    p <- object@p
    return(rnbinom(n, r, p))
  }
)

setMethod(
  "get.random.number",
  signature(n = "numeric", object = "Poisson"),
  function(n, object){
    mean <- object@mean
    return(rpois(n, mean))
  }
)

setMethod(
  "get.random.number",
  signature(n = "numeric", object = "Weibull"),
  function(n, object){
    threshold <- object@threshold
    shape <- object@shape
    scale <- object@scale
    return(threshold + rweibull(n, shape, scale)) 
  }
)

setMethod(
  "get.name",
  signature(object = "Distribution", type = "character"),
  function(object, type){
    names <- c("Custom", "GPareto", "lnorm", "NegBin", "Pareto", "Poisson", "RTPareto", "Weibull")
    class <- c("Custom", "GPareto", "lnorm", "NegBin", "Pareto", "Poisson", "RTPareto", "Weibull")
    liability <- c("Custom Distribution", "Generalized Pareto", "LogNormal", "Negative Binomial", "Truncated Pareto", "Poisson", "Truncated Pareto", "Weibull")
    GRM <- c("Custom Distribution", "General Pareto Distribution", "LogNormal Distribution", "Negative Binomial Distribution", "Pareto Distribution", "Poisson Distribution", "Pareto Distribution", "Weibull Distribution")
    distrnames <- data.frame(names, class, liability, GRM)
    row.names(distrnames) <- names
    
    value <- c(Distribution =  as.character(distrnames[which(distrnames$names==class(object)[1]), type]))
    return(value)
  }
)

setMethod(
  "get.name",
  signature(object = "Custom", type = "character"),
  function(object, type){
    names <- c("Custom", "GPareto", "lnorm", "NegBin", "Pareto", "Poisson", "RTPareto", "Weibull")
    class <- c("Custom", "GPareto", "lnorm", "NegBin", "Pareto", "Poisson", "RTPareto", "Weibull")
    liability <- c("Custom Distribution", "Generalized Pareto", "LogNormal", "Negative Binomial", "Truncated Pareto", "Poisson", "Truncated Pareto", "Weibull")
    GRM <- c("Custom Distribution", "General Pareto Distribution", "LogNormal Distribution", "Negative Binomial Distribution", "Pareto Distribution", "Poisson Distribution", "Pareto Distribution", "Weibull Distribution")
    distrnames <- data.frame(names, class, liability, GRM)
    row.names(distrnames) <- names
    
    value <- c(Distribution =  as.character(distrnames[which(distrnames$names==class(object)[1]), type]))
    return(value)
  }
)

setMethod(
  "get.quantile",
  signature(object = "Custom"),
  function(object){
    percent <- object@fit[, "Percentile"]
    value <- object@fit[, 2]
    quantile.f <- function(p) {
      return.value <- rep(NaN, length(p))
      pos <- p >= 0 & p <= 1
      if (sum(pos) != length(p)) {
        warning("In get.quantile(Custom) : NaNs produced")
      }
      else {
      }
      return.value[pos] <- approx(x = percent, y = value, xout = p[pos], 
                                  method = "linear")$y
      return(return.value)
    }
    return(quantile.f)
  }
)

setMethod(
  "get.quantile",
  signature(object = "GPareto"),
  function(object){
    threshold <- object@threshold
    ksi <- object@ksi
    sigma <- object@sigma
    quantile.f <- function(p) {
      if (ksi == 0) {
        return(threshold - sigma * log(1 - p))
      }
      else {
        return(threshold + (sigma/ksi) * ((1 - p)^(-ksi) - 
                                            1))
      }
    }
    return(quantile.f)
  }
)

setMethod(
  "get.quantile",
  signature(object = "lnorm"),
  function(object){
    threshold <- object@threshold
    meanlog <- object@meanlog
    sdlog <- object@sdlog
    quantile.f <- function(p) return(threshold + qlnorm(p, meanlog, 
                                                        sdlog))
    return(quantile.f)
  }
)

setMethod(
  "get.quantile",
  signature(object = "NegBin"),
  function(object){
    r <- object@r
    p <- object@p
    quantile.f <- function(x) return(qnbinom(x, r, p))
    return(quantile.f)
  }
)

setMethod(
  "get.quantile",
  signature(object = "Poisson"),
  function(object){
    mean <- object@mean
    quantile.f <- function(p) return(qpois(p, lambda))
    return(quantile.f)
  }
)

setMethod(
  "get.quantile",
  signature(object = "RTPareto"),
  function(object){
    threshold <- object@threshold
    PML <- object@PML
    alpha <- object@alpha
    quantile.f <- function(p) {
      return.value <- rep(NaN, length(p))
      pos <- p >= 0 & p <= 1
      if (sum(pos) != length(p)) 
        warning("In get.quantile(RTPareto) : NaNs produced")
      return.value[pos] <- threshold * (1 - p[pos] * (1 - (threshold/PML)^alpha))^(-1/alpha)
      return(return.value)
    }
    return(quantile.f)
  }
)

setMethod(
  "get.quantile",
  signature(object = "Weibull"),
  function(object){
    threshold <- object@threshold
    shape <- object@shape
    scale <- object@scale
    quantile.f <- function(p) return(qweibull(p, shape, scale) + 
                                       threshold)
    return(quantile.f)
  }
)

setMethod(
  "get.parameter",
  signature(object = "Custom", type = "character"),
  function(object, type){
    parameter <- switch(type, class = object@fit, liability = object@fit, 
                        GRM = object@fit)
    return(parameter)
  }
)

setMethod(
  "get.parameter",
  signature(object = "Distribution", type = "missing"),
  function(object, type){
    value <- get.parameter(object, type = "class")
    return(value)
  }
)

setMethod(
  "get.parameter",
  signature(object = "GPareto", type = "character"),
  function(object, type){
    parameter <- switch(type, class = c(threshold = object@threshold, 
                                        ksi = object@ksi, sigma = object@sigma), liability = c(Scale_RM = object@sigma, 
                                                                                               Shape_RM = object@ksi, Position_RM = object@threshold), 
                        GRM = c(Scale_RM = object@sigma, Shape_RM = object@ksi, 
                                Position_RM = object@threshold))
    return(parameter)
  }
)

setMethod(
  "get.parameter",
  signature(object = "lnorm", type = "character"),
  function(object, type){
    parameter <- switch(type, class = c(threshold = object@threshold, 
                                        meanlog = object@meanlog, sdlog = object@sdlog), liability = c(M_RM = (get.mean(object) - 
                                                                                                                 object@threshold), SD_RM = sqrt(get.var(object)), Position_RM = object@threshold), 
                        GRM = c(M_RM = (get.mean(object) - object@threshold), 
                                SD_RM = sqrt(get.var(object)), Position_RM = object@threshold))
    return(parameter)
  }
)

setMethod(
  "get.parameter",
  signature(object = "NegBin", type = "character"),
  function(object, type){
    parameter <- switch(type, class = c(r = object@r, p = object@p), 
                        liability = c(Mean = get.mean(object), Variance = get.var(object), 
                                      Param.NB.r = object@r, Param.NB.p = object@p), GRM = c(a = object@r, 
                                                                                             p = object@p))
    return(parameter)
  }
)

setMethod(
  "get.parameter",
  signature(object = "Poisson", type = "character"),
  function(object, type){
    # TC compatibility: the TC scripts read get.parameter(freq)["lambda"] (name used by
    # the internal DistributionS4 package); the multiline recode named it "mean".
    parameter <- switch(type, class = c(lambda = object@mean), 
                        liability = c(Mean = object@mean), GRM = c(Mean = object@mean))
    return(parameter)
  }
)

setMethod(
  "get.parameter",
  signature(object = "RTPareto", type = "character"),
  function(object, type){
    parameter <- switch(type, class = c(threshold = object@threshold, 
                                        PML = object@PML, alpha = object@alpha), liability = c(Alpha_RM = object@alpha, 
                                                                                               Maximum_RM = object@PML, Minimum_RM = object@threshold), 
                        GRM = c(Alpha_RM = object@alpha, Ballast_RM = 0, Position_RM = object@threshold, 
                                Minimum_RM = object@threshold, Maximum_RM = object@PML))
    return(parameter)
  }
)

setMethod(
  "get.parameter",
  signature(object = "Weibull", type = "character"),
  function(object, type){
    parameter <- switch(type, class = c(threshold = object@threshold, 
                                        shape = object@shape, scale = object@scale), liability = c(Scale_RM = (object@scale^(-object@shape)), 
                                                                                                   Shape_RM = object@shape, Position_RM = object@threshold), 
                        GRM = c(Scale_RM = (object@scale^(-object@shape)), Shape_RM = object@shape, 
                                Position_RM = object@threshold, `Lower Bound_RM` = 0, 
                                `Upper Bound_RM` = 0))
    return(parameter)
  }
)

setMethod(
  "write.distr",
  signature(object = "Custom", file = "character", type = "character"),
  function(object, file, type, sep, dec){
    name <- get.name(object, type = type)
    directory <- dirname(file)
    par <- c(filename = paste(directory, "/", name, "-", format(Sys.time(), 
                                                                "%Y.%m.%d-%H.%M.%S"), ".csv", sep = ""))
    res <- list()
    res[[1L]] <- unname(name)
    for (i in seq(along = par)) {
      res[[i + 1L]] <- unname(par[i])
    }
    names(res) <- c("Distribution", names(par))
    args <- list()
    args$x <- res
    args$file <- file
    args$row.names <- FALSE
    args$quote <- FALSE
    do.call(write.table, args)
    args <- list()
    args$col.names <- FALSE
    args$row.names <- FALSE
    cdf.table <- get.parameter(object, type = type)
    args$x <- cdf.table
    args$file <- par
    args$quote <- FALSE
    args$sep <- sep
    args$dec <- dec
    do.call(write.table, args)
  }
)

setMethod(
  "write.distr",
  signature(object = "Distribution", file = "character", type = "character"),
  function(object, file, type, sep, dec){
    name <- get.name(object, type = type)
    par <- get.parameter(object, type = type)
    res <- list()
    res[[1]] <- unname(name)
    for (i in seq(along = par)) {
      res[[i + 1]] <- unname(par[i])
    }
    names(res) <- c("Distribution", names(par))
    args <- list()
    args$x <- res
    args$file <- file
    args$row.names <- FALSE
    args$quote <- FALSE
    args$sep <- sep
    args$dec <- dec
    do.call(write.table, args)
  }
)

setMethod(
  "write.distr",
  signature(object = "list", file = "character", type = "character"),
  function(object, file, type, sep, dec){
    position.distr <- sapply(unlist(object), is, class = "Distribution")
    if (sum(position.distr) != 0) {
      distr.list <- unlist(object)[position.distr]
      args <- list()
      args$file <- file
      args$col.names <- FALSE
      args$type <- type
      for (i in seq(along = distr.list)) {
        args$object <- distr.list[[i]]
        if (i == 1) {
          do.call(write.distr, args)
          args$append <- TRUE
          args$sep <- sep
          args$dec <- dec
        }
        else {
          do.call(write.distr, args)
        }
      }
    }
    else {
      warning("list doesn't contain any element of class \"Distribution\" ! ")
    }
  }
)

is.square.matrix <- function (x) 
{
  if (!is.matrix(x)) 
    stop("argument x is not a matrix")
  return(nrow(x) == ncol(x))
}

is.symmetric.matrix <- function (x) 
{
  if (!is.matrix(x)) {
    stop("argument x is not a matrix")
  }
  if (!is.numeric(x)) {
    stop("argument x is not a numeric matrix")
  }
  if (!is.square.matrix(x)) 
    stop("argument x is not a square numeric matrix")
  return(sum(x == t(x)) == (nrow(x)^2))
}

is.positive.semi.definite <- function (x, tol = 0.00000001) 
{
  if (!is.square.matrix(x)) 
    stop("argument x is not a square matrix")
  if (!is.symmetric.matrix(x)) 
    stop("argument x is not a symmetric matrix")
  if (!is.numeric(x)) 
    stop("argument x is not a numeric matrix")
  eigenvalues <- eigen(x, only.values = TRUE)$values
  n <- nrow(x)
  for (i in 1:n) {
    if (abs(eigenvalues[i]) < tol) {
      eigenvalues[i] <- 0
    }
  }
  if (any(eigenvalues < 0)) {
    return(FALSE)
  }
  return(TRUE)
}

