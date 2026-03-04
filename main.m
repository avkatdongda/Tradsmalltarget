% main.m
clear; clc; close all;

% 1. 设置路径 (确保此时 MATLAB 的当前文件夹就是你截图里那个"传统方法"文件夹)
img_folder = 'E:\dimifrdata\data1\data1';
label_file = 'E:\dimifrdata\data_label\data1.txt';

% 2. 读取数据 (确保 load_dataset_1.m 里的逻辑用的是之前写的读取 txt 坐标并转 mask 的版本)
disp('开始加载数据集...');
[img_list, gt_list] = load_dataset_1(img_folder, label_file);

% 3. 跑第一个算法 WSLCM
algo1 = 'WSLCM';
disp(['正在运行算法: ', algo1, ' ...']);
saliency_maps_wslcm = run_algorithm_2(img_list, algo1);

% 4. 跑第二个算法 RLCM
algo2 = 'RLCM';
disp(['正在运行算法: ', algo2, ' ...']);
saliency_maps_rlcm = run_algorithm_2(img_list, algo2);

% 5. 绘制对比 ROC 曲线
disp('开始计算并绘制 ROC 曲线...');
figure('Name', '算法性能对比', 'Position', [100, 100, 600, 500]); 
hold on; grid on;

% 调用 plot_ROC_curve_3.m (注意你的 plot_ROC_curve_3 里面不要有 figure; 命令，不然会画到新窗口去)
plot_ROC_curve_3(saliency_maps_wslcm, gt_list, algo1);
plot_ROC_curve_3(saliency_maps_rlcm, gt_list, algo2);

title('ROC 曲线对比 (data1 序列)');
xlabel('虚警率 (False Alarm Rate)');
ylabel('检测率 (Probability of Detection)');
legend('Location', 'best');

% 对于红外小目标，为了拉开差距，通常会把 X 轴（虚警率）设置为对数坐标
% 跑通之后可以把下面这行取消注释看看效果
% set(gca, 'XScale', 'log'); 

disp('运行完毕！');