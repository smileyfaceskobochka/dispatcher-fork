#include <QApplication>
#include <QFontDatabase>
#include <QTranslator>

#include "mainwindow.h"

int main(int argc, char *argv[]) {
  QApplication a(argc, argv);

  QTranslator translator;
  if (translator.load("qt_ru", ":/translations")) {
    a.installTranslator(&translator);
  }

  QFontDatabase::addApplicationFont(":/fonts/CascadiaMono.ttf");

  MainWindow w;
  w.show();

  return a.exec();
}
