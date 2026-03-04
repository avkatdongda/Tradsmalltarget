% --- Module 1: Read Sequence Data and TXT Labels ---
function [img_list, gt_list] = load_dataset_1(img_folder, label_file)
    % 设定目标掩码的半径 (例如 radius=1 代表 3x3 的目标框，radius=2 代表 5x5)
    % 因为红外小目标通常在 2x2 到 9x9 像素之间，3x3 是个合理的基准
    target_radius = 1; 

    % 1. 解析 txt 标签文件
    fid = fopen(label_file, 'r');
    if fid == -1
        error('无法打开标签文件: %s', label_file);
    end
    
    % 读取第一行 (通常是元数据，如序列名、总帧数等，看截图是 "0 data1 399 1")，直接跳过
    fgetl(fid); 
    
    % 按格式解析后续行: frame:0 1 object:1 136 119
    % %d 匹配数字，匹配不到的字符串会被文本解析器按照格式跳过
    C = textscan(fid, 'frame:%d %d object:%d %d %d');
    fclose(fid);
    
    % 提取我们需要的数据
    frame_ids = C{1}; % 帧号，例如 0, 1, 2...
    x_coords = C{4};  % 目标的 X 坐标 (图像的列)
    y_coords = C{5};  % 目标的 Y 坐标 (图像的行)
    
    num_frames = length(frame_ids);
    img_list = cell(num_frames, 1);
    gt_list = cell(num_frames, 1);
    
    fprintf('正在加载数据序列，共找到 %d 个标注帧...\n', num_frames);
    
    % 2. 遍历每一帧，读取图像并生成 GT 掩码
    for i = 1:num_frames
        f_id = frame_ids(i);
        x_center = x_coords(i);
        y_center = y_coords(i);
        
        % 构建对应的图像文件名 (例如 '0.bmp')
        img_name = sprintf('%d.bmp', f_id);
        img_path = fullfile(img_folder, img_name);
        
        if ~exist(img_path, 'file')
            warning('找不到图像文件: %s，已跳过', img_path);
            continue;
        end
        
        % 读取图像
        img = imread(img_path);
        if size(img, 3) == 3
            img = rgb2gray(img);
        end
        img_list{i} = double(img);
        
        % 获取图像尺寸，用于限制坐标边界
        [h, w] = size(img);
        
        % 生成全黑的 Ground Truth 图像
        gt = zeros(h, w);
        
        % 确定目标的边界范围，并防止坐标越界
        % 注意：MATLAB矩阵索引是 (行, 列) = (y, x)
        row_start = max(1, y_center - target_radius);
        row_end   = min(h, y_center + target_radius);
        col_start = max(1, x_center - target_radius);
        col_end   = min(w, x_center + target_radius);
        
        % 将目标区域设为 1 (白色)
        gt(row_start:row_end, col_start:col_end) = 1;
        
        gt_list{i} = double(gt);
    end
    
    % 清理空单元格（如果有缺失的图像）
    empty_cells = cellfun(@isempty, img_list);
    img_list(empty_cells) = [];
    gt_list(empty_cells) = [];
    
    fprintf('成功加载并转换了 %d 帧图像与 Ground Truth。\n', length(img_list));
end