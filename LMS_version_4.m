clc
clear all  
  M = 128;
  mu = 0.01;
% P(z) system generation 
    p = impz(1,[1 -0.9 0.9]);
    p = p(1:M);
    ITER = 10e3;
    SNR=40; 
    Realization = 200;
    err_sqr=zeros(1,ITER); 

for m = 1:Realization
    %Initialization
    yn = zeros(1,ITER);                
    en = zeros(1,ITER);  
    w = zeros(M,1);
    x = zeros(M,1);
    xn = randn(1,ITER);
    dn = zeros(1,ITER);
%     W_all=zeros(M,1);
 %noise generation
    dn = filter(p,1,xn);
    var_dn = var(dn);
    var_noise = var_dn * 10^(-SNR / 10);
    vn = sqrt(var_noise) * randn(1, ITER);   %Generating Gaussian noise with the specified variance
    dn = dn' + vn; 

    %Adaptation
        for n = 1:ITER    
            x = [xn(n); x(1:end-1)];        % Input signal vector [x(n),x(n-1),...,x(n-M+1)]'
            yn(n) = w'*x;                   % Output signal
            en(n) = dn(n) - yn(n);          % Estimation error
            w = w + (mu*en(n))*x;           % Tap-weight adaptation
            W_all(n,:)=w';
        end
        %Square error computation
    err_sqr = err_sqr + en.^2;
end


%Plotting MSE
    figure;
    MSE = err_sqr./Realization;
    hold on; plot((0:length(MSE)-1)/1024,10*log10(MSE));
    xlabel('Number of iterations (\times 1024 input samples)');
    ylabel('Mean-square error (dB)');
    title('LMS MSE curve');
    grid on; 
   
 
