import os
from pathlib import Path

def merge_dart_files(lib_folder='lib', output_file='merged_code.txt'):
    """
    Объединяет все .dart файлы из указанной папки в один .txt файл
    """
    lib_path = Path(lib_folder)
    
    if not lib_path.exists():
        print(f"Папка {lib_folder} не найдена!")
        return
    
    # Собираем все .dart файлы рекурсивно
    dart_files = sorted(lib_path.rglob('*.dart'))
    
    if not dart_files:
        print("Не найдено ни одного .dart файла")
        return
    
    print(f"Найдено {len(dart_files)} файлов:")
    for f in dart_files:
        print(f"  - {f}")
    
    with open(output_file, 'w', encoding='utf-8') as outfile:
        for dart_file in dart_files:
            # Добавляем разделитель с именем файла
            outfile.write(f"\n{'='*80}\n")
            outfile.write(f"// Файл: {dart_file}\n")
            outfile.write(f"{'='*80}\n\n")
            
            try:
                with open(dart_file, 'r', encoding='utf-8') as infile:
                    content = infile.read()
                    outfile.write(content)
                    outfile.write('\n')
            except Exception as e:
                print(f"Ошибка чтения файла {dart_file}: {e}")
    
    print(f"\n✓ Все файлы объединены в {output_file}")

if __name__ == '__main__':
    merge_dart_files()
