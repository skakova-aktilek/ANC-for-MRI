 clc

clear all  
  M_p = 128;  
  M_w = 32;
  M_s = 32;
mu = 0.001;

% P(z) and S(z) system generation 
    p = impz(1,[1 -0.9 0.9]);
    p = p(1:M_p);
    s = impz(1,[1 -0.8 0.8]);  
    s = s(1:M_s);
%off-line modelling 
    s_h=s;         
    ITER = 1.5e3;
    Realization = 400;
    SNR=40;
    err_sqr=zeros(1,ITER); 
%     fs = 8000;  % Sampling frequency (Hz)
% duration = ITER/fs;  % Duration of the signal (seconds)
for m = 1:Realization
    %Initialization
    yn = zeros(1,ITER);                
    en = zeros(1,ITER);  
    w = zeros(M_w,1);
    dn = zeros(1,ITER);
    x = zeros(M_p,1);
    x_h = zeros(M_w,1);
    yn_h = zeros(1,ITER); 
    y = zeros(M_s,1); 
    xn_h = zeros(1, ITER);
    

 %signal generation
%     xn = randn(1,ITER);
%     t = 0:1/fs:duration-1/fs;  % Time vector
%     xn = sin(2 * pi * 1000 * t);  % Tonal noise at 1 kHz
[audio, fs] = audioread('be146e40b31167e.mp3');

% Resample the audio if necessary to match the desired sampling frequency
% fs_desired = 8000; % desired sampling frequency
% audio = resample(audio, fs_desired, fs);

% Convert stereo to mono if necessary

if size(audio, 2) > 1
    audio = mean(audio, 2);
end
% Normalize the audio to have maximum amplitude of 1


% Use the audio as input signal instead of random noise
xn = audio';

    dn = filter(p,1,xn);
 
 %noise generation
    var_dn = var(dn);
    var_noise = var_dn * 10^(-SNR / 10);
    vn = sqrt(var_noise) * randn(1, ITER);   %Generating Gaussian noise with the specified variance
    dn = dn' + vn; 


    %Adaptation
        for n = 1:ITER    
         
            x = [xn(n); x(1:end-1)];        % Input signal vector [x(n),x(n-1),...,x(n-M+1)]'
            yn(n) = w'*x(1:M_w);            % Output signal
            y = [yn(n); y(1:end-1)];        % Output signal vector
            yn_h(n) = s' * y;               % Filtered output signal 
            en(n) = dn(n) - yn_h(n);        % Estimation error
            yn_h(n) = s' * y;               % Filtered output signal 
            xn_h(n) = s_h'*x(1:M_s);        % Filtered input 
            x_h = [xn_h(n); x_h(1:end-1)];  % Filtered input  vector           
            w = w + (mu*en(n))*x_h;      % Tap-weight adaptation 

         
        end
        %Square error computation
    err_sqr = err_sqr + en.^2;
end


%Plotting
    figure;
    MSE = err_sqr./Realization;
    hold on; plot((0:length(MSE)-1)/1024,10*log10(MSE));
    xlabel('Number of iterations (\times 1024 input samples)');
    ylabel('Mean-square error (dB)');
    title('FxLMS MSE curve');
    grid on; 