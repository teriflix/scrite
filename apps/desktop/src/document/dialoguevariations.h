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

#ifndef DIALOGUEVARIATIONS_H
#define DIALOGUEVARIATIONS_H

#include <QPointer>
#include <QTextLayout>
#include <QVariantList>
#include <QQmlEngine>

#include "idialoguevariation.h"
#include "qobjectlistmodel.h"

class Scene;
class SceneElement;
class ProgressReport;
class ErrorReport;

class CopyTextVariation : public QObject, public IDialogueVariation
{
    Q_OBJECT
    Q_INTERFACES(IDialogueVariation)

public:
    explicit CopyTextVariation(QObject *parent = nullptr) : QObject(parent) { }

    // clang-format off
    Q_PROPERTY(QString name
               READ name
               CONSTANT)
    // clang-format on
    QString name() const override { return QStringLiteral("copy-text"); }

    // clang-format off
    Q_PROPERTY(QString title
               READ title
               CONSTANT)
    // clang-format on
    QString title() const override { return QStringLiteral("Copy Text"); }

    // clang-format off
    Q_PROPERTY(QString description
               READ description
               CONSTANT)
    // clang-format on
    QString description() const override
    {
        return QStringLiteral("Uses the text of the source variation as it is.");
    }

    // clang-format off
    Q_PROPERTY(QString configUi
               READ configUi
               CONSTANT)
    // clang-format on
    QString configUi() const override { return QString(); }

    // clang-format off
    Q_PROPERTY(ConfigUiMode configUiMode
               READ configUiMode
               CONSTANT)
    // clang-format on
    ConfigUiMode configUiMode() const override { return EmbeddedConfigUi; }

    bool initRun(QString *error) override
    {
        Q_UNUSED(error)
        return true;
    }
    bool beginRun(QString *error) override
    {
        Q_UNUSED(error)
        return true;
    }
    bool finishRun(QString *error) override
    {
        Q_UNUSED(error)
        return true;
    }

    int requestVariation(const QString &text, const QString &variationName,
                         const QObject *sceneElement, const QString &character) override;
    void cancelRequest(int requestId) override { Q_UNUSED(requestId) }

Q_SIGNALS:
    void variationResult(int requestId, const QString &variation, const QString &inText,
                         const QString &variationName, const QObject *sceneElement) override;

private:
    int m_nextRequestId = 0;
};

class SanscriptTransliterationVariation : public QObject, public IDialogueVariation
{
    Q_OBJECT
    Q_INTERFACES(IDialogueVariation)

public:
    explicit SanscriptTransliterationVariation(QObject *parent = nullptr);

    // clang-format off
    Q_PROPERTY(QString name
               READ name
               CONSTANT)
    // clang-format on
    QString name() const override { return QStringLiteral("sanscript-transliteration"); }

    // clang-format off
    Q_PROPERTY(QString title
               READ title
               CONSTANT)
    // clang-format on
    QString title() const override { return QStringLiteral("Sanscript Transliteration"); }

    // clang-format off
    Q_PROPERTY(QString description
               READ description
               CONSTANT)
    // clang-format on
    QString description() const override
    {
        return QStringLiteral("Transliterates the text of the source variation into another "
                              "Indian language, which the app can transliterate into.");
    }

    // clang-format off
    Q_PROPERTY(QString configUi
               READ configUi
               CONSTANT)
    // clang-format on
    QString configUi() const override
    {
        return QStringLiteral(
                "qrc:/Scrite/App/qml/dialogs/dialoguevariations/SanscriptTransliterationConfigUi"
                ".qml");
    }

    // clang-format off
    Q_PROPERTY(ConfigUiMode configUiMode
               READ configUiMode
               CONSTANT)
    // clang-format on
    ConfigUiMode configUiMode() const override { return EmbeddedConfigUi; }

    // clang-format off
    Q_PROPERTY(int languageCode
               READ languageCode
               WRITE setLanguageCode
               NOTIFY languageCodeChanged)
    // clang-format on
    void setLanguageCode(int val);
    int languageCode() const { return m_languageCode; }
    Q_SIGNAL void languageCodeChanged();

    // clang-format off
    Q_PROPERTY(QVariantList transliteratableLanguages
               READ transliteratableLanguages
               NOTIFY transliteratableLanguagesChanged)
    // clang-format on
    QVariantList transliteratableLanguages() const;
    Q_SIGNAL void transliteratableLanguagesChanged();

    bool initRun(QString *error) override
    {
        Q_UNUSED(error)
        return true;
    }
    bool beginRun(QString *error) override
    {
        Q_UNUSED(error)
        return true;
    }
    bool finishRun(QString *error) override
    {
        Q_UNUSED(error)
        return true;
    }

    int requestVariation(const QString &text, const QString &variationName,
                         const QObject *sceneElement, const QString &character) override;
    void cancelRequest(int requestId) override { Q_UNUSED(requestId) }

Q_SIGNALS:
    void variationResult(int requestId, const QString &variation, const QString &inText,
                         const QString &variationName, const QObject *sceneElement) override;

private:
    int m_nextRequestId = 0;
    int m_languageCode = -1;
};

class DialogueVariations : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("Use it as a singleton instead.")

public:
    enum ConfigUiMode {
        EmbeddedConfigUi = int(IDialogueVariation::EmbeddedConfigUi),
        DialogConfigUi = int(IDialogueVariation::DialogConfigUi)
    };
    Q_ENUM(ConfigUiMode)

    static DialogueVariations *instance();
    ~DialogueVariations() override;

    // clang-format off
    Q_PROPERTY(QString defaultVariation
               READ defaultVariation
               CONSTANT)
    // clang-format on
    QString defaultVariation() const;

    // clang-format off
    Q_PROPERTY(ObjectListModel *variationInterfaces
               READ variationInterfaces
               CONSTANT)
    // clang-format on
    ObjectListModel *variationInterfaces() const { return m_variationInterfaces; }

    // clang-format off
    Q_PROPERTY(ProgressReport *progressReport
               READ progressReport
               CONSTANT)
    // clang-format on
    ProgressReport *progressReport() const { return m_progressReport; }

    // clang-format off
    Q_PROPERTY(ErrorReport *errorReport
               READ errorReport
               CONSTANT)
    // clang-format on
    ErrorReport *errorReport() const { return m_errorReport; }

    Q_INVOKABLE bool add(QObject *variationInterface);
    Q_INVOKABLE bool prepare(QObject *variationInterface);
    Q_INVOKABLE int createDialogueVariations(const QString &variationName,
                                             const QString &sourceVariationName,
                                             const QList<int> &sceneIndexes,
                                             const QStringList &characterNames,
                                             QObject *variationInterface);
    Q_INVOKABLE int removeDialogueVariations(const QString &variationName,
                                             const QList<int> &sceneIndexes = QList<int>(),
                                             const QStringList &characterNames = QStringList());
    Q_INVOKABLE int renameDialogueVariations(const QString &fromName, const QString &toName);
    Q_INVOKABLE void abort();

Q_SIGNALS:
    void dialogueVariationsCreated(const QString &variationName, int created, int failed,
                                   int cancelled, int firstSceneIndex);
    void dialogueVariationsRemoved(const QString &variationName, int removed, int firstSceneIndex);

private Q_SLOTS:
    void onVariationResult(int requestId, const QString &variation, const QString &inText,
                           const QString &variationName, const QObject *sceneElement);

private:
    explicit DialogueVariations(QObject *parent = nullptr);

    struct PendingRequest
    {
        int requestId = -1;
        QString variationName;
        QVector<QTextLayout::FormatRange> textFormats;
        QPointer<SceneElement> element;
    };

    QList<Scene *> scenesOf(const QList<int> &sceneIndexes) const;
    bool isSpokenBy(Scene *scene, SceneElement *para, const QStringList &characterNames) const;
    void beginOperation(QObject *variationInterface);
    void finishOperation();
    void trackChangedScene(SceneElement *para);

private:
    int m_requestsPending = 0;
    int m_firstChangedSceneIndex = -1;
    int m_createdCount = 0;
    int m_failedCount = 0;
    int m_cancelledCount = 0;
    bool m_aborted = false;

    QList<PendingRequest> m_pendingRequests;

    ObjectListModel *m_variationInterfaces = nullptr;
    ProgressReport *m_progressReport = nullptr;
    ErrorReport *m_errorReport = nullptr;
    QPointer<QObject> m_activeInterface;
    QPointer<QObject> m_preparedInterface;
};

#endif // DIALOGUEVARIATIONS_H
