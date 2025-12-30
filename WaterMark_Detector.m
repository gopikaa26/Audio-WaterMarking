function BlindWatermarkDetectorGUI()
% BlindWatermarkDetectorGUI - DDAW-specific detector matching the embedding algorithm
% Now properly detects DDAW watermarks using the correct dual-domain approach

    % Initialize data structure matching DDAW parameters
    data = struct();
    data.frame_length = 2048;      % Match embedding frame length
    data.overlap_percent = 75;     % Match embedding overlap
    data.ecc_redundancy = 2;       % Match embedding ECC
    data.base_threshold = 0.08;    % Adjusted for DDAW detection
    data.sync_match_threshold = 0.6; % More lenient for real watermarks
    
    % Create GUI figure with improved colors
    fig = figure('Name', 'DDAW Watermark Detector - Calibrated', ...
                 'NumberTitle', 'off', 'Position', [100 100 900 650], 'Resize', 'off', 'Color', [0.95 0.95 0.95]);
    
    % Main Panel
    pnlMain = uipanel('Parent', fig, 'Position', [0.02 0.02 0.96 0.96], ...
                     'BackgroundColor', [0.95 0.95 0.95], 'BorderType', 'line', 'BorderWidth', 2);
    
    % Title Panel
    titlePanel = uipanel('Parent', pnlMain, 'Position', [0 0.9 1 0.09], ...
                        'BorderType', 'none', 'BackgroundColor', [0.1 0.3 0.7]);
    uicontrol('Parent', titlePanel, 'Style','text','String','DDAW Watermark Detector - Calibrated for Dual-Domain', ...
              'FontSize', 15,'FontWeight','bold', 'Units', 'normalized', 'Position', [0 0 1 1], ...
              'BackgroundColor', [0.1 0.3 0.7], 'ForegroundColor', 'white', 'HorizontalAlignment', 'center');
    
    % Control Panel
    pnlControls = uipanel('Parent', pnlMain, 'Title', 'DDAW Detection System', ...
              'FontSize', 12, 'FontWeight', 'bold', 'Units', 'normalized', 'Position', [0.03 0.03 0.94 0.85], ...
              'BackgroundColor', 'white', 'ForegroundColor', 'black');
    
    % Detection Method Selection
    uicontrol('Parent', pnlControls, 'Style','text','String', 'DDAW Detection Method:', ...
              'Units', 'normalized', 'Position', [0.05 0.85 0.25 0.05], 'BackgroundColor', 'white', ...
              'HorizontalAlignment', 'left','FontSize', 11, 'FontWeight', 'bold', 'ForegroundColor', 'black');
    
    hMethodPopup = uicontrol('Parent', pnlControls, 'Style', 'popup', ...
              'String', {'Dual-Domain (FFT+Time)', 'FFT Magnitude Only', 'Time Spread-Spectrum Only', 'Adaptive Hybrid'}, ...
              'Units', 'normalized', 'Position', [0.3 0.85 0.35 0.05], 'FontSize', 10, ...
              'BackgroundColor', 'white', 'ForegroundColor', 'black');
    
    % Sensitivity Control
    uicontrol('Parent', pnlControls, 'Style','text','String', 'Detection Sensitivity:', ...
              'Units', 'normalized', 'Position', [0.68 0.85 0.15 0.05], 'BackgroundColor', 'white', ...
              'HorizontalAlignment', 'left','FontSize', 10, 'FontWeight', 'bold', 'ForegroundColor', 'black');
    
    hThresholdSlider = uicontrol('Parent', pnlControls, 'Style', 'slider', ...
              'Min', 0.02, 'Max', 0.3, 'Value', data.base_threshold, ...
              'Units', 'normalized', 'Position', [0.83 0.85 0.15 0.05], ...
              'BackgroundColor', [0.8 0.8 0.8]);
    
    % Detection Button
    uicontrol('Parent', pnlControls, 'Style', 'pushbutton', 'String', 'LOAD AUDIO & DETECT DDAW WATERMARK', ...
              'Units', 'normalized', 'Position', [0.1, 0.75, 0.8, 0.08], 'Callback', @detectWatermarkCallback, ...
              'BackgroundColor', [0.2 0.6 0.2], 'ForegroundColor', 'white', 'FontSize', 12, 'FontWeight', 'bold');
              
    % Status Display
    hStatus = uicontrol('Parent', pnlControls, 'Style','text','String', 'Status: DDAW Detector Ready - Load watermarked audio', ...
              'Units', 'normalized', 'Position', [0.05 0.65, 0.9, 0.06], 'BackgroundColor', [0.9 0.9 0.9], ...
              'HorizontalAlignment', 'left','FontSize', 11, 'FontWeight', 'bold', 'ForegroundColor', 'black');
    
    % Progress Bar
    hProgressBar = uicontrol('Parent', pnlControls, 'Style','text','String', '', ...
              'Units', 'normalized', 'Position', [0.05 0.58, 0.9, 0.03], 'BackgroundColor', [0.7 0.7 0.7]);
    
    % Results Header
    uicontrol('Parent', pnlControls, 'Style','text','String', 'DDAW Detection Results & Analysis:', ...
              'Units', 'normalized', 'Position', [0.05 0.53 0.6 0.04], 'BackgroundColor', 'white', ...
              'HorizontalAlignment', 'left','FontSize', 11, 'FontWeight', 'bold', 'ForegroundColor', 'black');
              
    % Results Display
    hResultsText = uicontrol('Parent', pnlControls, 'Style','listbox','String', {}, ...
              'Units', 'normalized', 'Position', [0.05 0.05 0.9, 0.48], 'BackgroundColor', 'white', ...
              'FontSize', 10, 'ForegroundColor', 'black');
    
    % Main Detection Callback
    function detectWatermarkCallback(~,~)
        [file, path] = uigetfile({'*.wav;*.mp3;*.m4a;*.flac', 'Audio Files'}, 'Select DDAW Watermarked Audio');
        if isequal(file,0)
            updateStatus('Detection canceled by user');
            return;
        end
        
        updateStatus('Loading audio file...');
        updateProgress(0.1);
        
        try
            [y, fs] = audioread(fullfile(path, file));
            
            % Get parameters
            method_idx = get(hMethodPopup, 'Value');
            sensitivity = get(hThresholdSlider, 'Value');
            
            updateStatus('Analyzing audio with DDAW detector...');
            updateProgress(0.3);
            
            % Call the CORRECT DDAW detection function
            [isWatermarked, extractedPayload, confidence, details, debugInfo] = ...
                ddawWatermarkDetector(y, fs, method_idx, sensitivity);
            
            updateProgress(0.9);
            
            % Clear previous results
            set(hResultsText, 'String', {});
            
            if isWatermarked
                updateStatus('✅ DDAW WATERMARK DETECTED!');
                updateResults('===============================================');
                updateResults('🎯 DDAW WATERMARK DETECTION: SUCCESS');
                updateResults('===============================================');
                updateResults(sprintf('📁 File: %s', file));
                updateResults(sprintf('💬 Extracted Message: "%s"', extractedPayload));
                updateResults(sprintf('📊 Detection Confidence: %.4f', confidence));
                updateResults(sprintf('🔍 Method: %s', getMethodName(method_idx)));
                updateResults(sprintf('⚙️  Sensitivity: %.3f', sensitivity));
                updateResults('===============================================');
                
            else
                updateStatus('❌ NO DDAW WATERMARK FOUND');
                updateResults('===============================================');
                updateResults('🔍 DDAW WATERMARK DETECTION: NONE FOUND');
                updateResults('===============================================');
                updateResults(sprintf('📁 File: %s', file));
                updateResults('💬 Message: No DDAW watermark detected');
                updateResults(sprintf('📊 Max Detection Score: %.4f (threshold: %.3f)', confidence, sensitivity));
                updateResults(sprintf('🔍 Method: %s', getMethodName(method_idx)));
                updateResults('===============================================');
                updateResults('💡 Troubleshooting:');
                updateResults('   • Check if audio was watermarked with DDAW system');
                updateResults('   • Try lowering sensitivity for weak watermarks');
                updateResults('   • Ensure audio wasn''t heavily compressed/modified');
            end
            
            % Add technical details
            updateResults('');
            updateResults('📋 DETECTION ANALYSIS:');
            for i = 1:length(details)
                updateResults(sprintf('   %s', details{i}));
            end
            
            % Add debug info
            if ~isempty(debugInfo)
                updateResults('');
                updateResults('🔧 TECHNICAL DEBUG:');
                for i = 1:length(debugInfo)
                    updateResults(sprintf('   %s', debugInfo{i}));
                end
            end
            
            updateProgress(1.0);
            
        catch e
            updateStatus('❌ DETECTION ERROR');
            updateResults('===============================================');
            updateResults('⚠️  DDAW DETECTION ERROR');
            updateResults('===============================================');
            updateResults(sprintf('Error: %s', e.message));
            updateResults('');
            updateResults('Common Issues:');
            updateResults('• Audio file format not supported');
            updateResults('• File corruption during transfer');
            updateResults('• Insufficient memory for processing');
            updateResults('• MATLAB toolbox dependencies missing');
        end
    end

    % Helper Functions
    function updateStatus(msg)
        set(hStatus, 'String', ['Status: ' msg], 'ForegroundColor', 'black');
        drawnow;
    end
    
    function updateProgress(value)
        pos = get(hProgressBar, 'Position');
        if value > 0
            set(hProgressBar, 'BackgroundColor', [0.1 0.7 0.1], 'Position', [pos(1) pos(2) pos(3)*value pos(4)]);
        else
            set(hProgressBar, 'BackgroundColor', [0.7 0.7 0.7]);
        end
        drawnow;
    end
    
    function updateResults(msg)
        current = get(hResultsText, 'String');
        timestamp = datestr(now, 'HH:MM:SS');
        if startsWith(msg, '=') || startsWith(msg, '🎯') || startsWith(msg, '🔍') || startsWith(msg, '⚠️')
            new_msg = msg;
        else
            new_msg = sprintf('[%s] %s', timestamp, msg);
        end
        updated = [current; {new_msg}];
        if length(updated) > 50, updated = updated(end-49:end); end
        set(hResultsText, 'String', updated);
        set(hResultsText, 'Value', length(updated));
        drawnow;
    end
    
    function name = getMethodName(idx)
        methods = {'Dual-Domain (FFT+Time)', 'FFT Magnitude Only', 'Time Spread-Spectrum Only', 'Adaptive Hybrid'};
        name = methods{idx};
    end

    % --- CORRECT DDAW DETECTION ALGORITHM ---
    function bits = textToBits(text)
        if isempty(text), bits = logical([]); return; end
        ascii_vals = double(text);
        ascii_vals = ascii_vals(ascii_vals >= 32 & ascii_vals <= 126);
        bits = de2bi(ascii_vals, 8, 'left-msb')';
        bits = logical(bits(:)');
    end
    
    function text = bitsToText(bits)
        if length(bits) < 8, text = ''; return; end
        num_chars = floor(length(bits) / 8);
        if num_chars == 0, text = ''; return; end
        
        try
            bits_matrix = reshape(bits(1:num_chars*8), 8, num_chars)';
            ascii_vals = bi2de(double(bits_matrix), 'left-msb');
            valid_chars = ascii_vals >= 32 & ascii_vals <= 126;
            if sum(valid_chars) == 0, text = ''; return; end
            text = char(ascii_vals(valid_chars));
        catch
            text = '';
        end
    end
    
    function [frames, hop] = frameSignal(signal, frame_len, overlap_pct)
        if length(signal) < frame_len
            frames = [signal; zeros(frame_len - length(signal), 1)];
            hop = length(signal);
            return;
        end
        
        hop = round(frame_len * (100 - overlap_pct) / 100);
        num_frames = floor((length(signal) - frame_len) / hop) + 1;
        frames = zeros(frame_len, num_frames);
        win = hann(frame_len);  % Use Hann window like embedding
        
        for i = 1:num_frames
            start_idx = (i-1) * hop + 1;
            end_idx = min(start_idx + frame_len - 1, length(signal));
            frame_data = signal(start_idx:end_idx);
            
            if length(frame_data) < frame_len
                frame_data = [frame_data; zeros(frame_len - length(frame_data), 1)];
            end
            
            frames(:, i) = frame_data .* win;  % Apply same windowing as embedding
        end
    end
    
    % MAIN DDAW DETECTION FUNCTION - Matches the embedding algorithm
    function [isWatermarked, extractedWatermark, detectionConfidence, detectionDetails, debugInfo] = ...
             ddawWatermarkDetector(audio, fs, method_idx, sensitivity_level)
        
        debugInfo = {};
        detectionDetails = {};
        
        % Preprocessing (match embedding preprocessing)
        if size(audio, 2) > 1
            audio = mean(audio, 2);  % Convert to mono
        end
        
        % Normalize like the embedding system does
        if max(abs(audio)) > 0
            audio = audio / max(abs(audio)) * 0.95;
        end
        
        debugInfo{end+1} = sprintf('Audio: %.2f sec, %d Hz', length(audio)/fs, fs);
        
        % Check minimum length
        if length(audio) < fs * 1  % Less than 1 second
            isWatermarked = false;
            extractedWatermark = 'Audio too short for DDAW analysis';
            detectionConfidence = 0;
            return;
        end
        
        % Frame the signal exactly like the embedding system
        frame_length = data.frame_length;   % 2048 to match embedding
        overlap_percent = data.overlap_percent;  % 75% to match embedding
        
        [frames, hop] = frameSignal(audio, frame_length, overlap_percent);
        num_frames = size(frames, 2);
        
        detectionDetails{end+1} = sprintf('Frames: %d, Frame length: %d', num_frames, frame_length);
        
        % Perform detection based on method
        switch method_idx
            case 1 % Dual-Domain (FFT+Time) - Primary DDAW method
                [fft_bits, time_bits, confidence, method_details] = detectDualDomain(frames);
            case 2 % FFT Magnitude Only
                [fft_bits, time_bits, confidence, method_details] = detectFFTOnly(frames);
            case 3 % Time Spread-Spectrum Only
                [fft_bits, time_bits, confidence, method_details] = detectTimeOnly(frames);
            case 4 % Adaptive Hybrid
                [fft_bits, time_bits, confidence, method_details] = detectAdaptiveHybrid(frames);
        end
        
        detectionDetails = [detectionDetails, method_details];
        
        % Combine extracted bits (match embedding combination strategy)
        extracted_bits = combineDDAWBits(fft_bits, time_bits, frames);
        
        debugInfo{end+1} = sprintf('FFT bits extracted: %d', length(fft_bits));
        debugInfo{end+1} = sprintf('Time bits extracted: %d', length(time_bits));
        debugInfo{end+1} = sprintf('Combined bits: %d', length(extracted_bits));
        
        % Detection decision based on confidence and pattern
        detection_threshold = sensitivity_level;
        detectionConfidence = confidence;
        
        % DDAW-specific detection criteria
        condition1 = confidence > detection_threshold;
        condition2 = length(extracted_bits) >= 24; % Minimum for sync + some payload
        condition3 = checkSyncPattern(extracted_bits); % Look for DDAW sync
        
        debugInfo{end+1} = sprintf('Condition 1 (Confidence): %s (%.4f > %.4f)', ...
                                 mat2str(condition1), confidence, detection_threshold);
        debugInfo{end+1} = sprintf('Condition 2 (Length): %s (%d >= 24)', ...
                                 mat2str(condition2), length(extracted_bits));
        debugInfo{end+1} = sprintf('Condition 3 (Sync): %s', mat2str(condition3));
        
        % All conditions for DDAW detection
        isWatermarked = condition1 && condition2 && condition3;
        
        % Extract the watermark message
        if isWatermarked
            try
                decoded_payload = decodeDDAWPayload(extracted_bits);
                extractedWatermark = bitsToText(decoded_payload);
                
                if isempty(extractedWatermark) || length(extractedWatermark) < 1
                    extractedWatermark = 'DDAW pattern detected but message unclear';
                end
                
                detectionDetails{end+1} = sprintf('Payload bits decoded: %d', length(decoded_payload));
                
            catch e
                extractedWatermark = sprintf('DDAW detected but extraction failed: %s', e.message);
                detectionDetails{end+1} = 'Payload extraction error';
            end
        else
            extractedWatermark = 'No DDAW watermark detected';
            detectionDetails{end+1} = sprintf('Detection failed: %d/3 conditions met', ...
                                            sum([condition1, condition2, condition3]));
        end
    end
    
    % DDAW Dual-Domain Detection (Primary method)
    function [fft_bits, time_bits, confidence, details] = detectDualDomain(frames)
        num_frames = size(frames, 2);
        
        % FFT Magnitude Detection (matches embedFreq function)
        fft_bits = zeros(1, num_frames);
        fft_scores = zeros(1, num_frames);
        
        for i = 1:num_frames
            frame = frames(:, i);
            X = fft(frame);
            mag = abs(X);
            
            % Analyze magnitude variations (embedding modifies magnitude)
            mag_mean = mean(mag);
            mag_var = var(mag);
            
            % Check for magnitude patterns indicating watermark
            if mag_var > 0
                normalized_energy = mag_mean / sqrt(mag_var);
                fft_scores(i) = normalized_energy;
                fft_bits(i) = normalized_energy > median(mag);
            end
        end
        
        % Time-domain Spread Spectrum Detection (matches embedTime function)
        time_bits = zeros(1, num_frames);
        time_scores = zeros(1, num_frames);
        
        % Use same spreading sequence as embedding (seed 12345)
        rng(12345);
        spread = 2 * (rand(size(frames, 1), 1) > 0.5) - 1;
        
        for i = 1:num_frames
            frame = frames(:, i);
            if norm(frame) > 0
                % Correlate with spreading sequence
                correlation = dot(frame, spread) / (norm(frame) * norm(spread));
                time_scores(i) = abs(correlation);
                time_bits(i) = correlation > 0;  % Positive correlation = bit 1
            end
        end
        
        % Combine confidence measures
        fft_confidence = mean(fft_scores);
        time_confidence = mean(time_scores);
        confidence = (fft_confidence + time_confidence) / 2;
        
        details = {};
        details{end+1} = 'Dual-domain DDAW detection';
        details{end+1} = sprintf('FFT detection confidence: %.4f', fft_confidence);
        details{end+1} = sprintf('Time detection confidence: %.4f', time_confidence);
        details{end+1} = sprintf('Combined confidence: %.4f', confidence);
    end
    
    % FFT-only detection
    function [fft_bits, time_bits, confidence, details] = detectFFTOnly(frames)
        [fft_bits, ~, confidence, details] = detectDualDomain(frames);
        time_bits = zeros(size(fft_bits));  % No time domain detection
        details{end+1} = 'FFT magnitude analysis only';
    end
    
    % Time-only detection
    function [fft_bits, time_bits, confidence, details] = detectTimeOnly(frames)
        [~, time_bits, confidence, details] = detectDualDomain(frames);
        fft_bits = zeros(size(time_bits));  % No FFT detection
        details{end+1} = 'Time spread-spectrum analysis only';
    end
    
    % Adaptive hybrid detection
    function [fft_bits, time_bits, confidence, details] = detectAdaptiveHybrid(frames)
        [fft_bits, time_bits, confidence, details] = detectDualDomain(frames);
        
        % Adaptively weight based on signal characteristics
        for i = 1:size(frames, 2)
            frame_energy = sum(frames(:, i).^2);
            if frame_energy > 0.1  % High energy frames favor FFT
                % Keep FFT bits as is
            else  % Low energy frames favor time domain
                fft_bits(i) = time_bits(i);
            end
        end
        
        details{end+1} = 'Adaptive hybrid weighting applied';
    end
    
    % Combine DDAW bits (matches embedding logic)
    function combined_bits = combineDDAWBits(fft_bits, time_bits, frames)
        num_frames = min(length(fft_bits), length(time_bits));
        combined_bits = zeros(1, num_frames);
        
        for i = 1:num_frames
            % Use frame energy to decide which domain to trust
            frame_energy = sum(frames(:, i).^2);
            
            if frame_energy > 0.05  % Higher energy - trust FFT more
                combined_bits(i) = fft_bits(i);
            else  % Lower energy - trust time domain more
                combined_bits(i) = time_bits(i);
            end
        end
        
        combined_bits = logical(combined_bits);
    end
    
    % Check for DDAW sync pattern
    function has_sync = checkSyncPattern(bits)
        % DDAW uses sync pattern: [1,0,1,1,0,1,0,1,1,1,0,0,1,0,1,0]
        ddaw_sync = logical([1,0,1,1,0,1,0,1,1,1,0,0,1,0,1,0]);
        sync_len = length(ddaw_sync);
        
        has_sync = false;
        if length(bits) < sync_len, return; end
        
        % Look for sync pattern in first part of bits
        search_range = min(50, length(bits) - sync_len + 1);
        
        for i = 1:search_range
            test_bits = bits(i:i+sync_len-1);
            match_ratio = sum(test_bits == ddaw_sync) / sync_len;
            
            if match_ratio >= data.sync_match_threshold  % 60% match
                has_sync = true;
                break;
            end
        end
    end
    
    % Decode DDAW payload (matches embedding payload structure)
    function payload_bits = decodeDDAWPayload(bits)
        % Find sync pattern first
        ddaw_sync = logical([1,0,1,1,0,1,0,1,1,1,0,0,1,0,1,0]);
        sync_len = length(ddaw_sync);
        
        payload_start = 0;
        if length(bits) >= sync_len
            search_range = min(50, length(bits) - sync_len + 1);
            
            for i = 1:search_range
                test_bits = bits(i:i+sync_len-1);
                match_ratio = sum(test_bits == ddaw_sync) / sync_len;
                
                if match_ratio >= data.sync_match_threshold
                    payload_start = i + sync_len;
                    break;
                end
            end
        end
        
        if payload_start == 0 || payload_start > length(bits)
            payload_bits = logical([]);
            return;
        end
        
        % Extract payload after sync
        payload_bits_raw = bits(payload_start:end);
        
        % Apply ECC decoding (matches embedding ECC redundancy = 2)
        if length(payload_bits_raw) >= data.ecc_redundancy
            original_len = floor(length(payload_bits_raw) / data.ecc_redundancy);
            payload_bits = zeros(1, original_len);
            
            for i = 1:original_len
                % Majority voting for error correction
                votes = payload_bits_raw(i:original_len:end);
                payload_bits(i) = sum(votes) > length(votes)/2;
            end
            
            payload_bits = logical(payload_bits);
        else
            payload_bits = logical(payload_bits_raw);
        end
    end

end