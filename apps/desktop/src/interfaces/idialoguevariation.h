/****************************************************************************
**
** Copyright (C) 2026 Prashanth N Udupa
** Author: Prashanth N Udupa (prashanth@scrite.io,
**                            prashanth.udupa@gmail.com)
**
** This code is distributed under GPL v3. Complete text of the license
** can be found here: https://www.gnu.org/licenses/gpl-3.0.txt
**
** This file is provided AS IS with NO WARRANTY OF ANY KIND, INCLUDING THE
** WARRANTY OF DESIGN, MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE.
**
****************************************************************************/

#ifndef IDIALOGUEVARIATION_H
#define IDIALOGUEVARIATION_H

#include <QObject>
#include <QString>

class IDialogueVariation
{
public:
    virtual ~IDialogueVariation() { }

    virtual QString name() const = 0;
    virtual QString title() const = 0;
    virtual QString description() const = 0;

    virtual QString configUi() const = 0;

    enum ConfigUiMode { EmbeddedConfigUi, DialogConfigUi };
    virtual ConfigUiMode configUiMode() const = 0;

    virtual int requestVariation(const QString &text, const QString &variationName,
                                 const QObject *sceneElement, const QString &character) = 0;
    virtual void cancelRequest(int requestId) = 0;

    virtual bool initRun(QString *error) = 0;
    virtual bool beginRun(QString *error) = 0;
    virtual bool finishRun(QString *error) = 0;

    virtual QString statusReport() const { return QString(); }

    virtual void variationResult(int requestId, const QString &variation, const QString &inText,
                                 const QString &variationName, const QObject *sceneElement) = 0;
};

Q_DECLARE_INTERFACE(IDialogueVariation, "Scrite.App.IDialogueVariation")

#endif // IDIALOGUEVARIATION_H
