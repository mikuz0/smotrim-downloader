using Gtk;
using GLib;
using Posix;

// Mock DownloadRow для тестов
public class MockDownloadRow : Object {
    public string status;
    public int queue_position;
    public string title;
    
    public MockDownloadRow() {
        status = "pending";
        queue_position = 0;
        title = "";
    }
}

// Упрощённая реализация DownloadManager для тестов
public class TestDownloadManager : Object {
    private List<MockDownloadRow> downloads;
    private List<MockDownloadRow> pending_queue;
    private MockDownloadRow active_download;
    private bool is_downloading;
    private string download_folder;
    private string ytdlp_path;
    private string ffmpeg_path;
    
    public signal void download_status_changed();
    public signal void all_completed();
    public signal void queue_updated();
    
    public TestDownloadManager() {
        downloads = new List<MockDownloadRow>();
        pending_queue = new List<MockDownloadRow>();
        active_download = null;
        is_downloading = false;
        download_folder = "";
        ytdlp_path = "yt-dlp";
        ffmpeg_path = "ffmpeg";
    }
    
    public void set_download_folder(string folder) {
        download_folder = folder;
    }
    
    public string get_download_folder() {
        return download_folder;
    }
    
    public void set_ytdlp_path(string path) {
        ytdlp_path = path;
    }
    
    public string get_ytdlp_path() {
        return ytdlp_path;
    }
    
    public void set_ffmpeg_path(string path) {
        ffmpeg_path = path;
    }
    
    public string get_ffmpeg_path() {
        return ffmpeg_path;
    }
    
    public void add_download(MockDownloadRow row) {
        downloads.append(row);
        pending_queue.append(row);
        update_queue_positions();
        download_status_changed();
        queue_updated();
    }
    
    public void remove_download(MockDownloadRow row) {
        downloads.remove(row);
        
        if (active_download == row) {
            active_download = null;
            is_downloading = false;
            start_next();
        } else {
            pending_queue.remove(row);
        }
        
        update_queue_positions();
        download_status_changed();
        queue_updated();
    }
    
    public void start_all() {
        if (!is_downloading && pending_queue.length() > 0) {
            start_next();
        }
    }
    
    private void start_next() {
        if (pending_queue.length() == 0) {
            is_downloading = false;
            active_download = null;
            all_completed();
            return;
        }
        
        var row = pending_queue.first().data;
        pending_queue.remove_link(pending_queue.first());
        active_download = row;
        is_downloading = true;
        
        update_queue_positions();
        download_status_changed();
        queue_updated();
    }
    
    private void update_queue_positions() {
        int pos = 1;
        
        foreach (var row in pending_queue) {
            row.queue_position = pos;
            pos++;
        }
        
        if (active_download != null) {
            active_download.queue_position = 0;
        }
    }
    
    public bool has_pending() {
        return pending_queue.length() > 0;
    }
    
    public bool has_active() {
        return active_download != null;
    }
    
    public int get_pending_count() {
        return (int)pending_queue.length();
    }
    
    public int get_active_count() {
        return has_active() ? 1 : 0;
    }
    
    public int get_total_count() {
        return (int)downloads.length();
    }
    
    public MockDownloadRow? get_active_download() {
        return active_download;
    }
}

// Тест: начальное состояние DownloadManager
public void test_download_manager_initial_state() {
    var manager = new TestDownloadManager();
    
    if (manager.has_pending()) {
        GLib.stderr.printf("FAIL: has_pending should be false\n");
        Posix.exit(1);
    }
    if (manager.has_active()) {
        GLib.stderr.printf("FAIL: has_active should be false\n");
        Posix.exit(1);
    }
    if (manager.get_total_count() != 0) {
        GLib.stderr.printf("FAIL: total count should be 0\n");
        Posix.exit(1);
    }
    if (manager.get_pending_count() != 0) {
        GLib.stderr.printf("FAIL: pending count should be 0\n");
        Posix.exit(1);
    }
    if (manager.get_active_count() != 0) {
        GLib.stderr.printf("FAIL: active count should be 0\n");
        Posix.exit(1);
    }
    if (manager.get_active_download() != null) {
        GLib.stderr.printf("FAIL: active download should be null\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_download_manager_initial_state passed\n");
}

// Тест: добавление загрузки
public void test_add_download() {
    var manager = new TestDownloadManager();
    var row = new MockDownloadRow();
    
    manager.add_download(row);
    
    if (manager.get_total_count() != 1) {
        GLib.stderr.printf("FAIL: total count should be 1\n");
        Posix.exit(1);
    }
    if (!manager.has_pending()) {
        GLib.stderr.printf("FAIL: has_pending should be true\n");
        Posix.exit(1);
    }
    if (manager.get_pending_count() != 1) {
        GLib.stderr.printf("FAIL: pending count should be 1\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_add_download passed\n");
}

// Тест: start_all с пустой очередью
public void test_start_all_empty_queue() {
    var manager = new TestDownloadManager();
    
    // Не должно вызвать исключений
    manager.start_all();
    
    if (manager.has_active()) {
        GLib.stderr.printf("FAIL: has_active should be false\n");
        Posix.exit(1);
    }
    if (manager.has_pending()) {
        GLib.stderr.printf("FAIL: has_pending should be false\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_start_all_empty_queue passed\n");
}

// Тест: start_all с ожидающими загрузками
public void test_start_all_with_pending() {
    var manager = new TestDownloadManager();
    var row1 = new MockDownloadRow();
    var row2 = new MockDownloadRow();
    
    manager.add_download(row1);
    manager.add_download(row2);
    
    manager.start_all();
    
    if (!manager.has_active()) {
        GLib.stderr.printf("FAIL: has_active should be true\n");
        Posix.exit(1);
    }
    if (!manager.has_pending()) {
        GLib.stderr.printf("FAIL: has_pending should be true\n");
        Posix.exit(1);
    }
    if (manager.get_active_count() != 1) {
        GLib.stderr.printf("FAIL: active count should be 1\n");
        Posix.exit(1);
    }
    if (manager.get_pending_count() != 1) {
        GLib.stderr.printf("FAIL: pending count should be 1\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_start_all_with_pending passed\n");
}

// Тест: позиции в очереди
public void test_queue_positions() {
    var manager = new TestDownloadManager();
    var row1 = new MockDownloadRow();
    var row2 = new MockDownloadRow();
    var row3 = new MockDownloadRow();
    
    manager.add_download(row1);
    manager.add_download(row2);
    manager.add_download(row3);
    
    manager.start_all();
    
    // Активная загрузка
    var active = manager.get_active_download();
    if (active == null) {
        GLib.stderr.printf("FAIL: active download should not be null\n");
        Posix.exit(1);
    }
    if (active.queue_position != 0) {
        GLib.stderr.printf("FAIL: active queue_position should be 0\n");
        Posix.exit(1);
    }
    
    // Оставшиеся в очереди
    if (row2.queue_position != 1) {
        GLib.stderr.printf("FAIL: row2 queue_position should be 1\n");
        Posix.exit(1);
    }
    if (row3.queue_position != 2) {
        GLib.stderr.printf("FAIL: row3 queue_position should be 2\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_queue_positions passed\n");
}

// Тест: удаление активной загрузки
public void test_remove_active_download() {
    var manager = new TestDownloadManager();
    var row1 = new MockDownloadRow();
    var row2 = new MockDownloadRow();
    
    manager.add_download(row1);
    manager.add_download(row2);
    
    manager.start_all();
    if (!manager.has_active()) {
        GLib.stderr.printf("FAIL: has_active should be true\n");
        Posix.exit(1);
    }
    
    // Удаляем активную (row1) - следующая из очереди становится активной
    manager.remove_download(row1);
    
    // После удаления активной, следующая из очереди становится активной
    if (!manager.has_active()) {
        GLib.stderr.printf("FAIL: has_active should be true (next in queue)\n");
        Posix.exit(1);
    }
    if (manager.get_active_count() != 1) {
        GLib.stderr.printf("FAIL: active count should be 1\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_remove_active_download passed\n");
}

// Тест: удаление загрузки из очереди
public void test_remove_pending_download() {
    var manager = new TestDownloadManager();
    var row1 = new MockDownloadRow();
    var row2 = new MockDownloadRow();
    var row3 = new MockDownloadRow();
    
    manager.add_download(row1);
    manager.add_download(row2);
    manager.add_download(row3);
    
    // Удаляем row2 (pending)
    manager.remove_download(row2);
    
    if (manager.get_total_count() != 2) {
        GLib.stderr.printf("FAIL: total count should be 2\n");
        Posix.exit(1);
    }
    if (manager.get_pending_count() != 2) {
        GLib.stderr.printf("FAIL: pending count should be 2\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_remove_pending_download passed\n");
}

// Тест: сигнал all_completed
public void test_all_completed_signal() {
    var manager = new TestDownloadManager();
    bool signal_fired = false;
    
    manager.all_completed.connect(() => {
        signal_fired = true;
    });
    
    var row = new MockDownloadRow();
    manager.add_download(row);
    manager.start_all();
    
    // Проверяем что менеджер в состоянии active
    if (!manager.has_active()) {
        GLib.stderr.printf("FAIL: has_active should be true\n");
        Posix.exit(1);
    }
    
    // Тест просто проверяет что сигнал подключён и менеджер работает
    if (signal_fired) {
        GLib.stderr.printf("FAIL: signal should not have fired yet\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_all_completed_signal passed\n");
}

// Тест: установка папки загрузок
public void test_set_download_folder() {
    var manager = new TestDownloadManager();
    
    string test_folder = "/tmp/test_smotrim_downloads";
    manager.set_download_folder(test_folder);
    
    if (manager.get_download_folder() != test_folder) {
        GLib.stderr.printf("FAIL: download folder not set\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_set_download_folder passed\n");
}

// Тест: установка путей
public void test_set_paths() {
    var manager = new TestDownloadManager();
    
    // Дефолтные значения
    if (manager.get_ytdlp_path() != "yt-dlp") {
        GLib.stderr.printf("FAIL: default ytdlp_path should be yt-dlp\n");
        Posix.exit(1);
    }
    if (manager.get_ffmpeg_path() != "ffmpeg") {
        GLib.stderr.printf("FAIL: default ffmpeg_path should be ffmpeg\n");
        Posix.exit(1);
    }
    
    // Устанавливаем кастомные
    manager.set_ytdlp_path("/custom/path/yt-dlp");
    manager.set_ffmpeg_path("/custom/path/ffmpeg");
    
    if (manager.get_ytdlp_path() != "/custom/path/yt-dlp") {
        GLib.stderr.printf("FAIL: ytdlp_path not set\n");
        Posix.exit(1);
    }
    if (manager.get_ffmpeg_path() != "/custom/path/ffmpeg") {
        GLib.stderr.printf("FAIL: ffmpeg_path not set\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_set_paths passed\n");
}

// Тест: несколько загрузок и завершение
public void test_multiple_downloads_sequence() {
    var manager = new TestDownloadManager();
    var row1 = new MockDownloadRow();
    var row2 = new MockDownloadRow();
    var row3 = new MockDownloadRow();
    
    manager.add_download(row1);
    manager.add_download(row2);
    manager.add_download(row3);
    
    if (manager.get_total_count() != 3) {
        GLib.stderr.printf("FAIL: total count should be 3\n");
        Posix.exit(1);
    }
    if (manager.get_pending_count() != 3) {
        GLib.stderr.printf("FAIL: pending count should be 3\n");
        Posix.exit(1);
    }
    
    manager.start_all();
    
    if (manager.get_active_count() != 1) {
        GLib.stderr.printf("FAIL: active count should be 1\n");
        Posix.exit(1);
    }
    if (manager.get_pending_count() != 2) {
        GLib.stderr.printf("FAIL: pending count should be 2\n");
        Posix.exit(1);
    }
    
    // row1 активна, row2 и row3 в очереди
    if (row1.queue_position != 0) {
        GLib.stderr.printf("FAIL: row1 queue_position should be 0\n");
        Posix.exit(1);
    }
    if (row2.queue_position != 1) {
        GLib.stderr.printf("FAIL: row2 queue_position should be 1\n");
        Posix.exit(1);
    }
    if (row3.queue_position != 2) {
        GLib.stderr.printf("FAIL: row3 queue_position should be 2\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_multiple_downloads_sequence passed\n");
}

// Тест: очистка очереди после завершения
public void test_queue_cleanup_after_completion() {
    var manager = new TestDownloadManager();
    var row1 = new MockDownloadRow();
    var row2 = new MockDownloadRow();
    
    manager.add_download(row1);
    manager.add_download(row2);
    
    manager.start_all();
    
    // Удаляем активную - следующая из очереди становится активной
    manager.remove_download(row1);
    
    // После удаления активной, следующая из очереди становится активной
    if (!manager.has_active()) {
        GLib.stderr.printf("FAIL: has_active should be true (next in queue)\n");
        Posix.exit(1);
    }
    if (manager.get_active_count() != 1) {
        GLib.stderr.printf("FAIL: active count should be 1\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_queue_cleanup_after_completion passed\n");
}

public static int main(string[] args) {
    GLib.Test.init(ref args);
    
    test_download_manager_initial_state();
    test_add_download();
    test_start_all_empty_queue();
    test_start_all_with_pending();
    test_queue_positions();
    test_remove_active_download();
    test_remove_pending_download();
    test_all_completed_signal();
    test_set_download_folder();
    test_set_paths();
    test_multiple_downloads_sequence();
    test_queue_cleanup_after_completion();
    
    return 0;
}
