function m = evaluate_recon(p0_true, p0_rec)
%EVALUATE_RECON  Image quality metrics of a reconstruction against ground truth.
%
%   m = evaluate_recon(p0_true, p0_rec) returns a struct with
%     rmse : root mean squared error
%     psnr : peak signal-to-noise ratio in dB (peak = max of the ground truth)
%     ssim : structural similarity index (Wang et al. 2004), in [-1, 1]
%     corr : Pearson correlation (insensitive to an overall scaling)
%
%   Both images must be on the same grid.

err    = p0_rec - p0_true;
m.rmse = sqrt(mean(err(:).^2));
m.psnr = 20*log10(max(p0_true(:)) / m.rmse);
% Image Processing Toolbox ssim: Gaussian window (sigma 1.5), K1 = 0.01,
% K2 = 0.03; dynamic range L set to the peak of the ground truth.
m.ssim = ssim(p0_rec, p0_true, 'DynamicRange', max(p0_true(:)));
c      = corrcoef(p0_true(:), p0_rec(:));
m.corr = c(1, 2);
end
