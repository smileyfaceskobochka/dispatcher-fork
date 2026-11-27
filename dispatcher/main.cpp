#include <QApplication>
#include <QFontDatabase>
#include <QLibraryInfo>
#include <QTimer>
#include <QTranslator>
#include <QInputDialog>
#include <QMessageBox>

#include <cstdlib>
#include <string>

#include "mainwindow.h"

int main(int argc, char *argv[]) {
  QApplication a(argc, argv);
  a.setAttribute(Qt::AA_DisableWindowContextHelpButton);

  QTranslator translator;
  if (translator.load("qt_ru", ":/translations")) {
    a.installTranslator(&translator);
  }

  QFontDatabase::addApplicationFont(":/fonts/CascadiaMono.ttf");

#ifdef DISPATCHER_SCREENSHOT
  /*
   * Автоматический захват вкладок: Ф. И. О., файл задания и каталог вывода
   * берутся из переменных окружения.
   */
  auto student = qEnvironmentVariable("DISPATCHER_STUDENT");
  auto taskFile = qEnvironmentVariable("DISPATCHER_TASKFILE");
  auto outDir = qEnvironmentVariable("DISPATCHER_OUTDIR");
  if (student.isEmpty() || taskFile.isEmpty() || outDir.isEmpty()) {
    return 1;
  }

  MainWindow w(student);
  w.show();
  QTimer::singleShot(500, &w, [&w, taskFile, outDir]() {
    w.captureTasks(taskFile, outDir);
  });

  return a.exec();
#else

  bool ok;
  QString student = "";
  while (true) {
    student =
        QInputDialog::getText(
            nullptr, "Ввод данных", "Фамилия И. О.", QLineEdit::Normal, "", &ok)
            .simplified();

    if (ok && student.isEmpty()) {
      QMessageBox::warning(nullptr, "Ошибка", "Введите свои Ф. И. О.");
    } else {
      break;
    }
  }

  if (!ok) {
    return 0;
  }

  MainWindow w(student);
  w.show();

  return a.exec();
#endif
}
