function [Fa_all, Pd_all] = plot_ROC_curve_3(saliency_maps, gt_list, algo_name)
    num_thresholds = 100; % 阈值划分的个数
    thresholds = linspace(0, 1, num_thresholds);
    
    Pd_all = zeros(1, num_thresholds);
    Fa_all = zeros(1, num_thresholds);
    
    num_imgs = length(saliency_maps);
    
    fprintf('>>> 开始评估 %s 的 ROC 曲线...\n', algo_name);
    
    % --- 预计算阶段 ---
    gt_cc_list = cell(num_imgs, 1);
    total_targets = 0;
    total_pixels = 0;
    
    for i = 1:num_imgs
        gt = gt_list{i};
        cc = bwconncomp(gt); 
        gt_cc_list{i} = cc;
        total_targets = total_targets + cc.NumObjects;
        total_pixels = total_pixels + numel(gt);
    end
    
    t_start = tic; % 启动计时器
    report_step = 10; % 每算 10 个阈值播报一次
    
    % --- 阈值遍历评估阶段 ---
    for t_idx = 1:num_thresholds
        thresh = thresholds(t_idx);
        detected_targets = 0;
        false_alarm_pixels = 0;
        
        for i = 1:num_imgs
            s_map = saliency_maps{i};
            gt = gt_list{i};
            cc_gt = gt_cc_list{i}; 
            
            bw_res = s_map >= thresh;
            
            % 目标级 Pd 计算
            for k = 1:cc_gt.NumObjects
                if any(bw_res(cc_gt.PixelIdxList{k}))
                    detected_targets = detected_targets + 1;
                end
            end
            
            % 像素级 Fa 计算
            false_alarms = sum(bw_res(:) == 1 & gt(:) == 0); 
            false_alarm_pixels = false_alarm_pixels + false_alarms;
        end
        
        Pd_all(t_idx) = detected_targets / (total_targets + eps);
        Fa_all(t_idx) = false_alarm_pixels / (total_pixels + eps);
        
        % --- 进度播报 ---
        if mod(t_idx, report_step) == 0 || t_idx == num_thresholds
            t_elapsed = toc(t_start);
            t_remaining = (t_elapsed / t_idx) * (num_thresholds - t_idx);
            fprintf('    阈值进度: %3d/%d | 已用时: %5.1fs | 预计剩余: %5.1fs\n', ...
                t_idx, num_thresholds, t_elapsed, t_remaining);
        end
    end
    
    plot(Fa_all, Pd_all, 'LineWidth', 2, 'DisplayName', algo_name);
    fprintf('>>> %s ROC 评估完成！\n\n', algo_name);
end