gtk = dependency('gtk+-3.0', version: '>=3.24')
glib = dependency('glib-2.0', version: '>=2.50')

# Тест для Settings - mock реализация
test_settings = executable('test_settings',
    'test_settings.vala',
    dependencies: [gtk, glib],
    vala_args: ['--pkg=posix']
)

# Тест для DownloadManager - mock реализация
test_download_manager = executable('test_download_manager',
    'test_download_manager.vala',
    dependencies: [gtk, glib],
    vala_args: ['--pkg=posix']
)

# Тест для утилит DownloadRow - не требует исходных файлов
test_download_row_utils = executable('test_download_row_utils',
    'test_download_row_utils.vala',
    dependencies: [gtk, glib],
    vala_args: ['--pkg=posix']
)

test('settings', test_settings)
test('download_manager', test_download_manager)
test('download_row_utils', test_download_row_utils)
