function data = mg_hand_demo()
% 三个细网格内点、一个粗网格内点。返回页面手算的精确数值。
L = 16 * [2,-1,0; -1,2,-1; 0,-1,2];
P = [1/2;1;1/2];
R = P'/2;
uStar = [1;2;1];
b = L*uStar;
u0 = zeros(3,1);
uPre = u0 + (2/3)*(b - L*u0)./diag(L);
r = b - L*uPre;
eH = (R*L*P) \ (R*r);
uCorrected = uPre + P*eH;
uPost = uCorrected + (2/3)*(b - L*uCorrected)./diag(L);

A4 = L^2;
A4H = R*A4*P;
invisible = [1;0;-1];
afterSmooth = invisible - 0.5*(A4*invisible)./diag(A4);
data = struct('uPre', uPre, 'residual', r, 'eH', eH, ...
    'uCorrected', uCorrected, 'uPost', uPost, 'uStar', uStar, ...
    'fourthGalerkin', A4H, 'fourthRediscretized', (2/(1/2)^2)^2, ...
    'fourthCoarseResidual', R*A4*invisible, ...
    'fourthAfterSmooth', afterSmooth);
disp(data)
end
