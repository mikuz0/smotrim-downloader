using Posix;

using Gtk;
using GLib;

// Утилиты для тестирования DownloadRow
public class TestUtils : Object {
    
    // Копия функции format_size из DownloadRow для тестирования
    public static string format_size(int64 bytes) {
        if (bytes < 1024) return @"$bytes B";
        if (bytes < 1024 * 1024) return @"$(bytes / 1024) KB";
        if (bytes < 1024 * 1024 * 1024) return @"$(bytes / (1024 * 1024)) MB";
        return @"$(bytes / (1024 * 1024 * 1024)) GB";
    }
    
    // Копия логики get_filename
    public static string get_filename(string title) {
        if (title != "") return title + ".mp4";
        return "video.mp4";
    }
    
    // Копия логики can_remove
    public static bool can_remove(string status) {
        return status == "finished" || status == "error" || status == "cancelled";
    }
}

// Тест: форматирование размера в байтах
public void test_format_size_bytes() {
    if (TestUtils.format_size(0) != "0 B") {
        GLib.stderr.printf("FAIL: 0 bytes should be 0 B\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(500) != "500 B") {
        GLib.stderr.printf("FAIL: 500 bytes should be 500 B\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(1023) != "1023 B") {
        GLib.stderr.printf("FAIL: 1023 bytes should be 1023 B\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_format_size_bytes passed\n");
}

// Тест: форматирование размера в килобайтах
public void test_format_size_kb() {
    if (TestUtils.format_size(1024) != "1 KB") {
        GLib.stderr.printf("FAIL: 1024 bytes should be 1 KB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(1536) != "1 KB") {
        GLib.stderr.printf("FAIL: 1536 bytes should be 1 KB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(10240) != "10 KB") {
        GLib.stderr.printf("FAIL: 10240 bytes should be 10 KB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(1048575) != "1023 KB") {
        GLib.stderr.printf("FAIL: 1048575 bytes should be 1023 KB\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_format_size_kb passed\n");
}

// Тест: форматирование размера в мегабайтах
public void test_format_size_mb() {
    if (TestUtils.format_size(1048576) != "1 MB") {
        GLib.stderr.printf("FAIL: 1048576 bytes should be 1 MB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(52428800) != "50 MB") {
        GLib.stderr.printf("FAIL: 52428800 bytes should be 50 MB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(104857600) != "100 MB") {
        GLib.stderr.printf("FAIL: 104857600 bytes should be 100 MB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(1073741823) != "1023 MB") {
        GLib.stderr.printf("FAIL: 1073741823 bytes should be 1023 MB\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_format_size_mb passed\n");
}

// Тест: форматирование размера в гигабайтах
public void test_format_size_gb() {
    if (TestUtils.format_size(1073741824) != "1 GB") {
        GLib.stderr.printf("FAIL: 1073741824 bytes should be 1 GB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(2147483648) != "2 GB") {
        GLib.stderr.printf("FAIL: 2147483648 bytes should be 2 GB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(5368709120) != "5 GB") {
        GLib.stderr.printf("FAIL: 5368709120 bytes should be 5 GB\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_format_size_gb passed\n");
}

// Тест: получение имени файла с заголовком
public void test_get_filename_with_title() {
    if (TestUtils.get_filename("Мой фильм") != "Мой фильм.mp4") {
        GLib.stderr.printf("FAIL: filename with title failed\n");
        Posix.exit(1);
    }
    if (TestUtils.get_filename("Video 123") != "Video 123.mp4") {
        GLib.stderr.printf("FAIL: filename with title failed\n");
        Posix.exit(1);
    }
    if (TestUtils.get_filename("Test_File") != "Test_File.mp4") {
        GLib.stderr.printf("FAIL: filename with title failed\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_get_filename_with_title passed\n");
}

// Тест: получение имени файла без заголовка
public void test_get_filename_without_title() {
    if (TestUtils.get_filename("") != "video.mp4") {
        GLib.stderr.printf("FAIL: filename without title failed\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_get_filename_without_title passed\n");
}

// Тест: can_remove для завершённых загрузок
public void test_can_remove_finished() {
    if (!TestUtils.can_remove("finished")) {
        GLib.stderr.printf("FAIL: can_remove should be true for finished\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_can_remove_finished passed\n");
}

// Тест: can_remove для ошибок
public void test_can_remove_error() {
    if (!TestUtils.can_remove("error")) {
        GLib.stderr.printf("FAIL: can_remove should be true for error\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_can_remove_error passed\n");
}

// Тест: can_remove для отменённых загрузок
public void test_can_remove_cancelled() {
    if (!TestUtils.can_remove("cancelled")) {
        GLib.stderr.printf("FAIL: can_remove should be true for cancelled\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_can_remove_cancelled passed\n");
}

// Тест: can_remove для активных загрузок
public void test_can_remove_pending() {
    if (TestUtils.can_remove("pending")) {
        GLib.stderr.printf("FAIL: can_remove should be false for pending\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_can_remove_pending passed\n");
}

// Тест: can_remove для загружающихся
public void test_can_remove_downloading() {
    if (TestUtils.can_remove("downloading")) {
        GLib.stderr.printf("FAIL: can_remove should be false for downloading\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_can_remove_downloading passed\n");
}

// Тест: can_remove для обрабатывающихся
public void test_can_remove_processing() {
    if (TestUtils.can_remove("processing")) {
        GLib.stderr.printf("FAIL: can_remove should be false for processing\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_can_remove_processing passed\n");
}

// Тест: граничные значения format_size
public void test_format_size_boundaries() {
    if (TestUtils.format_size(1023) != "1023 B") {
        GLib.stderr.printf("FAIL: boundary 1023 should be 1023 B\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(1024) != "1 KB") {
        GLib.stderr.printf("FAIL: boundary 1024 should be 1 KB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(1048575) != "1023 KB") {
        GLib.stderr.printf("FAIL: boundary 1048575 should be 1023 KB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(1048576) != "1 MB") {
        GLib.stderr.printf("FAIL: boundary 1048576 should be 1 MB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(1073741823) != "1023 MB") {
        GLib.stderr.printf("FAIL: boundary 1073741823 should be 1023 MB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(1073741824) != "1 GB") {
        GLib.stderr.printf("FAIL: boundary 1073741824 should be 1 GB\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_format_size_boundaries passed\n");
}

// Тест: большие значения
public void test_format_size_large_values() {
    if (TestUtils.format_size(1099511627776) != "1024 GB") {
        GLib.stderr.printf("FAIL: large value 1099511627776 should be 1024 GB\n");
        Posix.exit(1);
    }
    if (TestUtils.format_size(5497558138880) != "5120 GB") {
        GLib.stderr.printf("FAIL: large value 5497558138880 should be 5120 GB\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_format_size_large_values passed\n");
}

public static int main(string[] args) {
    GLib.Test.init(ref args);
    
    test_format_size_bytes();
    test_format_size_kb();
    test_format_size_mb();
    test_format_size_gb();
    test_get_filename_with_title();
    test_get_filename_without_title();
    test_can_remove_finished();
    test_can_remove_error();
    test_can_remove_cancelled();
    test_can_remove_pending();
    test_can_remove_downloading();
    test_can_remove_processing();
    test_format_size_boundaries();
    test_format_size_large_values();
    
    return 0;
}
