% coef_q17 = readmatrix('../data/fir/fir31ord_coeff_q17.txt');
% sum(coef_q17)
% sum(coef_q17)/2^17

rtl_cic = readmatrix('../sim/out/cic_out_rtl.txt');
rtl_cic = rtl_cic(:);

disp(rtl_cic(1:30).');
fprintf('RTL CIC min/max = [%d, %d]\n', min(rtl_cic), max(rtl_cic));