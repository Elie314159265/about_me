% ISS-Controller の数値例
%   図1: 確実性等価コントローラの有限時間発散と ISS-Controller の比較（1 次系）
%   図2: ISS-Controller による追従誤差とパラメータ推定値（2 次系）
% 実行すると、このファイルと同じフォルダに PDF の図を出力する。
% SPDX-License-Identifier: MIT

outputFolder = fileparts(mfilename("fullpath"));

%% 1 次系: xdot = u + x^2*theta
theta = 3;
x0 = 1;                 % x(0)*thetatilde(0) = 3 > 2
kappaScalar = 1;
xMax = 1e4;             % 発散とみなす大きさ
opts = odeset(RelTol=1e-9, AbsTol=1e-10, ...
    Events=@(t, s) escapeEvent(s, xMax));
s0 = [x0; 0; x0; 0];    % [x; chi; xi; thetahat]

[tCe, sCe, tEscape] = ode15s(@(t, s) scalarLoop(s, theta, 0), [0 10], s0, opts);
[tIss, sIss] = ode15s(@(t, s) scalarLoop(s, theta, kappaScalar), [0 10], s0, opts);

p = x0*theta;
tEscapeIdeal = 0.5*log(p/(p - 2));
tIdeal = linspace(0, tEscapeIdeal*(1 - 1e-6), 2000);
xIdeal = 2*x0./(p*exp(-tIdeal) + (2 - p)*exp(tIdeal));

fprintf("escape time: analytic best case %.4f, simulated %.4f\n", tEscapeIdeal, tEscape);
fprintf("scalar ISS: max|x| = %.4f, x(10) = %.3e, thetahat(10) = %.4f\n", ...
    max(abs(sIss(:,1))), sIss(end,1), sIss(end,4));

colorCe = "#D95319"; colorIss = "#0072BD"; colorError = "#7E2F8E";   % 左右の図で共通
fig = figure(Visible="off", Position=[100 100 760 340], Color="w", ...
    DefaultAxesFontSize=12, DefaultLegendFontSize=12);
tiledlayout(1, 2, TileSpacing="compact", Padding="compact");
nexttile; hold on; grid on; box on
plot(tCe, sCe(:,1), "-", Color=colorCe, LineWidth=1.5)
plot(tIdeal, xIdeal, "--", Color="k", LineWidth=1.5)
plot(tIss, sIss(:,1), "-.", Color=colorIss, LineWidth=1.5)
xlim([0 1]); ylim([0 20])
xlabel("$t$", Interpreter="latex"); ylabel("$x(t)$", Interpreter="latex")
legend("CE + identifier", "CE, $\tilde\theta=\tilde\theta(0)e^{-t}$", ...
    "ISS + identifier", Interpreter="latex", Location="northoutside")
nexttile; hold on; grid on; box on
plot(tIss, sIss(:,1), "-.", Color=colorIss, LineWidth=1.5)
plot(tIss, theta - sIss(:,4), ":", Color=colorError, LineWidth=1.8)
xlabel("$t$", Interpreter="latex")
legend("$x$ (ISS)", "$\tilde\theta$ (ISS)", Interpreter="latex", Location="northoutside")
exportgraphics(fig, fullfile(outputFolder, "scalar_escape.pdf"), ContentType="vector");

%% 2 次系: x1dot = x2 + x1^2*theta, x2dot = u, yr = sin(t)
theta = 1;
c = [1 1];
g2 = 1;
kappa = [1 1];
opts = odeset(RelTol=1e-8, AbsTol=1e-10);
s0 = [0; 1; 0; 0; 0];   % [x1; x2; chi; xi; thetahat], z(0) = 0
tEval = linspace(0, 40, 8001);

[t, s] = ode15s(@(t, s) secondOrderLoop(t, s, theta, c, kappa, g2), tEval, s0, opts);
z1 = s(:,1) - sin(t);
fprintf("max|z1| = %.4f, max|z1| on t>=30: %.3e; thetahat(40) = %.4f\n", ...
    max(abs(z1)), max(abs(z1(t >= 30))), s(end,5));

fig = figure(Visible="off", Position=[100 100 760 300], Color="w", ...
    DefaultAxesFontSize=12, DefaultLegendFontSize=12);
tiledlayout(1, 2, TileSpacing="compact", Padding="compact");
nexttile; hold on; grid on; box on
plot(t, z1, "-", LineWidth=1.5)
xlabel("$t$", Interpreter="latex"); ylabel("$z_1=x_1-y_{\rm r}$", Interpreter="latex")
nexttile; hold on; grid on; box on
plot(t, s(:,5), "-", LineWidth=1.5)
yline(theta, "--", LineWidth=1.5)
ylim([0 1.2])
xlabel("$t$", Interpreter="latex")
legend("$\hat\theta$", "$\theta$", Interpreter="latex", Location="southeast")
exportgraphics(fig, fullfile(outputFolder, "second_order_tracking.pdf"), ContentType="vector");

%% ローカル関数
function [value, isTerminal, direction] = escapeEvent(s, xMax)
value = abs(s(1)) - xMax;
isTerminal = 1;
direction = 0;
end

function ds = scalarLoop(s, theta, kappa)
% kappa = 0 で確実性等価コントローラになる
x = s(1); chi = s(2); xi = s(3); thetaHat = s(4);
phi = x^2;
u = -x - phi*thetaHat - kappa*phi^2*x;
ds = [u + phi*theta
      -chi + phi
      -xi + x + u
      chi/(1 + chi^2)*(x - chi*thetaHat - xi)];
end

function ds = secondOrderLoop(t, s, theta, c, kappa, g2)
x1 = s(1); x2 = s(2); chi = s(3); xi = s(4); thetaHat = s(5);
u = issController(t, x1, x2, thetaHat, c, kappa, g2);
phi = x1^2;
ds = [x2 + phi*theta
      u
      -chi + phi
      -xi + x1 + x2
      chi/(1 + chi^2)*(x1 - chi*thetaHat - xi)];
end

function u = issController(t, x1, x2, thetaHat, c, kappa, g2)
yr = sin(t); dyr = cos(t); ddyr = -sin(t);
phi = x1^2;
z1 = x1 - yr;
alpha1 = -c(1)*z1 - phi*thetaHat - kappa(1)*phi^2*z1;
dAlpha1dx1 = -c(1) - 2*x1*thetaHat - kappa(1)*(4*x1^3*z1 + phi^2);
dAlpha1dyr = c(1) + kappa(1)*phi^2;
dAlpha1dth = -phi;
z2 = x2 - dyr - alpha1;
w2 = -dAlpha1dx1*phi;
s2 = kappa(2)*w2^2 + g2*dAlpha1dth^2;
alpha2 = -z1 - c(2)*z2 - w2*thetaHat + dAlpha1dx1*x2 + dAlpha1dyr*dyr - s2*z2;
u = alpha2 + ddyr;
end
