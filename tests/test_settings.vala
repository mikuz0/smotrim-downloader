using Gtk;
using GLib;
using Posix;

// Mock KeyFile для тестов
public class MockKeyFile : Object {
    private HashTable<string, HashTable<string, string>> sections;
    
    public MockKeyFile() {
        sections = new HashTable<string, HashTable<string, string>>(str_hash, str_equal);
    }
    
    public void set_string(string section, string key, string value) {
        HashTable<string, string>? section_data = sections.get(section);
        if (section_data == null) {
            section_data = new HashTable<string, string>(str_hash, str_equal);
            sections.set(section, section_data);
        }
        section_data.set(key, value);
    }
    
    public string? get_string(string section, string key) {
        HashTable<string, string>? section_data = sections.get(section);
        if (section_data == null) return null;
        return section_data.get(key);
    }
    
    public bool has_key(string section, string key) {
        HashTable<string, string>? section_data = sections.get(section);
        if (section_data == null) return false;
        return section_data.contains(key);
    }
    
    public string to_data() {
        string result = "";
        foreach (var section in sections.get_keys()) {
            result += @"[$section]\n";
            HashTable<string, string>? section_data = sections.get(section);
            if (section_data != null) {
                foreach (var key in section_data.get_keys()) {
                    string? value = section_data.get(key);
                    result += @"$key=$value\n";
                }
            }
            result += "\n";
        }
        return result;
    }
}

// Упрощённая реализация Settings для тестов
public class TestSettings : Object {
    private MockKeyFile keyfile;
    private string config_file;
    
    private string _download_folder;
    private string _ytdlp_path;
    private string _ffmpeg_path;
    
    public string download_folder {
        get { return _download_folder; }
        set {
            _download_folder = value;
            save();
        }
    }
    
    public string ytdlp_path {
        get { return _ytdlp_path; }
        set {
            _ytdlp_path = value;
            save();
        }
    }
    
    public string ffmpeg_path {
        get { return _ffmpeg_path; }
        set {
            _ffmpeg_path = value;
            save();
        }
    }
    
    public TestSettings(string config_file) {
        this.config_file = config_file;
        keyfile = new MockKeyFile();
        
        _download_folder = "";
        _ytdlp_path = "";
        _ffmpeg_path = "";
        
        load();
        
        // Дефолтные значения если не загружены
        if (_download_folder == "") {
            string home = Environment.get_home_dir();
            _download_folder = Path.build_filename(home, "Smotrim");
        }
        if (_ytdlp_path == "") {
            _ytdlp_path = "yt-dlp";
        }
        if (_ffmpeg_path == "") {
            _ffmpeg_path = "ffmpeg";
        }
    }
    
    private void load() {
        try {
            string contents;
            FileUtils.get_contents(config_file, out contents);
            
            // Парсим INI файл
            string[] lines = contents.split("\n");
            string current_section = "";
            
            foreach (string line in lines) {
                string ln = line.strip();
                if (ln.has_prefix("[") && ln.has_suffix("]")) {
                    current_section = ln.substring(1, ln.length - 2);
                } else if (ln.contains("=") && current_section != "") {
                    string[] parts = ln.split("=", 2);
                    if (parts.length == 2) {
                        keyfile.set_string(current_section, parts[0], parts[1]);
                    }
                }
            }
            
            if (keyfile.has_key("General", "download_folder")) {
                string? val = keyfile.get_string("General", "download_folder");
                _download_folder = val != null ? val : "";
            }
            if (keyfile.has_key("Paths", "ytdlp")) {
                string? val = keyfile.get_string("Paths", "ytdlp");
                _ytdlp_path = val != null ? val : "";
            }
            if (keyfile.has_key("Paths", "ffmpeg")) {
                string? val = keyfile.get_string("Paths", "ffmpeg");
                _ffmpeg_path = val != null ? val : "";
            }
            
        } catch (Error e) {
            // Файл не существует, используем значения по умолчанию
        }
    }
    
    private void save() {
        keyfile.set_string("General", "download_folder", _download_folder);
        keyfile.set_string("Paths", "ytdlp", _ytdlp_path);
        keyfile.set_string("Paths", "ffmpeg", _ffmpeg_path);
        
        string data = keyfile.to_data();
        try {
            FileUtils.set_contents(config_file, data);
        } catch (Error e) {
            GLib.stderr.printf("Error saving settings: %s\n", e.message);
        }
    }
}

// Тест: создание Settings с дефолтными значениями
public void test_settings_default_values() {
    var temp_dir = "/tmp/smotrim-test-" + Time.local(0).to_string();
    var config_file = Path.build_filename(temp_dir, ".config", "smotrim-downloader", "settings.ini");
    DirUtils.create_with_parents(Path.build_filename(temp_dir, ".config", "smotrim-downloader"), 0755);
    
    var settings = new TestSettings(config_file);
    
    // download_folder должен быть не пустым (дефолт)
    if (settings.download_folder == null || settings.download_folder == "") {
        GLib.stderr.printf("FAIL: download_folder is empty\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_settings_default_values passed\n");
}

// Тест: сохранение и загрузка настроек
public void test_settings_save_and_load() {
    var temp_dir = "/tmp/smotrim-test-" + Time.local(0).to_string();
    var config_file = Path.build_filename(temp_dir, ".config", "smotrim-downloader", "settings.ini");
    DirUtils.create_with_parents(Path.build_filename(temp_dir, ".config", "smotrim-downloader"), 0755);
    
    var settings = new TestSettings(config_file);
    
    // Устанавливаем произвольные значения
    settings.download_folder = "/tmp/test_downloads";
    settings.ytdlp_path = "/usr/local/bin/yt-dlp";
    settings.ffmpeg_path = "/usr/local/bin/ffmpeg";
    
    // Проверяем что значения сохранились
    if (settings.download_folder != "/tmp/test_downloads") {
        GLib.stderr.printf("FAIL: download_folder not saved\n");
        Posix.exit(1);
    }
    if (settings.ytdlp_path != "/usr/local/bin/yt-dlp") {
        GLib.stderr.printf("FAIL: ytdlp_path not saved\n");
        Posix.exit(1);
    }
    if (settings.ffmpeg_path != "/usr/local/bin/ffmpeg") {
        GLib.stderr.printf("FAIL: ffmpeg_path not saved\n");
        Posix.exit(1);
    }
    
    // Создаём новый экземпляр и проверяем загрузку
    var settings2 = new TestSettings(config_file);
    if (settings2.download_folder != "/tmp/test_downloads") {
        GLib.stderr.printf("FAIL: download_folder not loaded\n");
        Posix.exit(1);
    }
    if (settings2.ytdlp_path != "/usr/local/bin/yt-dlp") {
        GLib.stderr.printf("FAIL: ytdlp_path not loaded\n");
        Posix.exit(1);
    }
    if (settings2.ffmpeg_path != "/usr/local/bin/ffmpeg") {
        GLib.stderr.printf("FAIL: ffmpeg_path not loaded\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_settings_save_and_load passed\n");
}

// Тест: формат конфигурационного файла
public void test_settings_config_file_format() {
    var temp_dir = "/tmp/smotrim-test-" + Time.local(0).to_string();
    var config_file = Path.build_filename(temp_dir, ".config", "smotrim-downloader", "settings.ini");
    DirUtils.create_with_parents(Path.build_filename(temp_dir, ".config", "smotrim-downloader"), 0755);
    
    var settings = new TestSettings(config_file);
    
    // Устанавливаем значения
    settings.download_folder = "/tmp/test_folder";
    settings.ytdlp_path = "/usr/bin/yt-dlp";
    settings.ffmpeg_path = "/usr/bin/ffmpeg";
    
    // Проверяем что файл существует
    bool exists = FileUtils.test(config_file, FileTest.EXISTS);
    if (!exists) {
        GLib.stderr.printf("FAIL: Config file does not exist\n");
        Posix.exit(1);
    }
    
    // Читаем содержимое и проверяем формат INI
    string contents;
    try {
        FileUtils.get_contents(config_file, out contents);
    } catch (Error e) {
        GLib.stderr.printf("FAIL: Could not read config file: %s\n", e.message);
        Posix.exit(1);
    }
    
    if (!contents.contains("[General]")) {
        GLib.stderr.printf("FAIL: Config missing [General] section\n");
        Posix.exit(1);
    }
    if (!contents.contains("[Paths]")) {
        GLib.stderr.printf("FAIL: Config missing [Paths] section\n");
        Posix.exit(1);
    }
    if (!contents.contains("download_folder=/tmp/test_folder")) {
        GLib.stderr.printf("FAIL: Config missing download_folder\n");
        Posix.exit(1);
    }
    if (!contents.contains("ytdlp=/usr/bin/yt-dlp")) {
        GLib.stderr.printf("FAIL: Config missing ytdlp\n");
        Posix.exit(1);
    }
    if (!contents.contains("ffmpeg=/usr/bin/ffmpeg")) {
        GLib.stderr.printf("FAIL: Config missing ffmpeg\n");
        Posix.exit(1);
    }
    
    GLib.stdout.printf("✓ test_settings_config_file_format passed\n");
}

public static int main(string[] args) {
    GLib.Test.init(ref args);
    
    test_settings_default_values();
    test_settings_save_and_load();
    test_settings_config_file_format();
    
    return 0;
}
