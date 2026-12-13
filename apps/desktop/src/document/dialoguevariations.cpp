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

#include "dialoguevariations.h"

#include "errorreport.h"
#include "languageengine.h"
#include "progressreport.h"
#include "scritedocument.h"
#include "screenplay.h"
#include "scene.h"
#include "structure.h"
#include "undoredo.h"

#include <QApplication>
#include <QTimer>

///////////////////////////////////////////////////////////////////////////////

int CopyTextVariation::requestVariation(const QString &text, const QString &variationName,
                                        const QObject *sceneElement, const QString &)
{
    const int requestId = ++m_nextRequestId;

    QMetaObject::invokeMethod(
            this,
            [=]() {
                emit CopyTextVariation::variationResult(requestId, text.trimmed(), text,
                                                        variationName, sceneElement);
            },
            Qt::QueuedConnection);

    return requestId;
}

///////////////////////////////////////////////////////////////////////////////

SanscriptTransliterationVariation::SanscriptTransliterationVariation(QObject *parent)
    : QObject(parent)
{
    connect(LanguageEngine::instance(), &LanguageEngine::transliterationOptionsUpdated, this,
            &SanscriptTransliterationVariation::transliteratableLanguagesChanged);
}

void SanscriptTransliterationVariation::setLanguageCode(int val)
{
    if (m_languageCode == val)
        return;

    m_languageCode = val;
    emit languageCodeChanged();
}

QVariantList SanscriptTransliterationVariation::transliteratableLanguages() const
{
    QVariantList ret;

    AbstractLanguagesModel *languages = LanguageEngine::instance()->availableLanguages();
    for (int i = 0; i < languages->count(); i++) {
        const Language language = languages->languageAt(i);
        if (!language.isValid())
            continue;

        bool canTransliterate = false;
        const QList<TransliterationOption> options = language.transliterationOptions();
        for (const TransliterationOption &option : options) {
            if (option.inApp && option.isValid()) {
                canTransliterate = true;
                break;
            }
        }

        if (!canTransliterate)
            continue;

        QVariantMap item;
        item.insert(QStringLiteral("code"), language.code);
        item.insert(QStringLiteral("name"), language.name());
        ret.append(item);
    }

    return ret;
}

int SanscriptTransliterationVariation::requestVariation(const QString &text,
                                                        const QString &variationName,
                                                        const QObject *sceneElement,
                                                        const QString &)
{
    const Language language =
            LanguageEngine::instance()->availableLanguages()->findLanguage(m_languageCode);
    if (!language.isValid())
        return -1;

    const QList<TransliterationOption> options = language.transliterationOptions();
    TransliterationOption option;
    for (const TransliterationOption &iter : options) {
        if (iter.inApp && iter.isValid()) {
            option = iter;
            break;
        }
    }

    if (!option.isValid())
        return -1;

    const QString variation = option.transliterateParagraph(text);
    if (variation.trimmed().isEmpty())
        return -1;

    const int requestId = ++m_nextRequestId;

    QMetaObject::invokeMethod(
            this,
            [=]() {
                emit SanscriptTransliterationVariation::variationResult(
                        requestId, variation, text, variationName, sceneElement);
            },
            Qt::QueuedConnection);

    return requestId;
}

///////////////////////////////////////////////////////////////////////////////

DialogueVariations *DialogueVariations::instance()
{
    static QPointer<DialogueVariations> theInstance(new DialogueVariations(qApp));
    return theInstance;
}

DialogueVariations::DialogueVariations(QObject *parent) : QObject(parent)
{
    m_variationInterfaces = new ObjectListModel(this);
    m_progressReport = new ProgressReport(this);
    m_errorReport = new ErrorReport(this);

    this->add(new CopyTextVariation(this));
    this->add(new SanscriptTransliterationVariation(this));
}

DialogueVariations::~DialogueVariations() { }

QString DialogueVariations::defaultVariation() const
{
    return SceneElementTextVariation::defaultName;
}

bool DialogueVariations::add(QObject *variationInterface)
{
    if (qobject_cast<IDialogueVariation *>(variationInterface) == nullptr
        || m_variationInterfaces->list().contains(variationInterface))
        return false;

    m_variationInterfaces->include(variationInterface);

    return true;
}

bool DialogueVariations::prepare(QObject *variationInterface)
{
    if (m_activeInterface != nullptr) {
        m_errorReport->setErrorMessage(
                QStringLiteral("Another create or remove dialogue variations operation is in "
                               "progress."));
        return false;
    }

    IDialogueVariation *vari = qobject_cast<IDialogueVariation *>(variationInterface);
    if (vari == nullptr) {
        m_errorReport->setErrorMessage(
                QStringLiteral("The given variation interface is not valid."));
        return false;
    }

    if (m_preparedInterface != nullptr && m_preparedInterface.data() != variationInterface) {
        IDialogueVariation *prepared = qobject_cast<IDialogueVariation *>(m_preparedInterface);
        if (prepared != nullptr) {
            QString error;
            if (!prepared->finishRun(&error) && !error.isEmpty())
                m_errorReport->addWarning(error);
        }
    }

    QString error;
    if (!vari->initRun(&error)) {
        m_errorReport->setErrorMessage(error.isEmpty()
                                               ? QStringLiteral("The variation interface could "
                                                                "not be initialised.")
                                               : error);
        return false;
    }

    m_preparedInterface = variationInterface;

    return true;
}

int DialogueVariations::createDialogueVariations(const QString &variationName,
                                                 const QString &sourceVariationName,
                                                 const QList<int> &sceneIndexes,
                                                 const QStringList &characterNames,
                                                 QObject *variationInterface)
{
    if (m_activeInterface != nullptr) {
        m_errorReport->setErrorMessage(
                QStringLiteral("Another create or remove dialogue variations operation is in "
                               "progress."));
        return 0;
    }

    IDialogueVariation *vari = qobject_cast<IDialogueVariation *>(variationInterface);

    m_errorReport->clear();

    if (vari == nullptr) {
        m_errorReport->setErrorMessage(
                QStringLiteral("The given variation interface is not valid."));
        return 0;
    }

    Structure *structure = ScriteDocument::instance()->structure();

    QString name2 = variationName.trimmed();
    if (name2.isEmpty()) {
        const QStringList existingNames = structure->sceneElementVariationNames();
        int nr = 1;
        while (existingNames.contains(QStringLiteral("Variation %1").arg(nr), Qt::CaseInsensitive))
            ++nr;
        name2 = QStringLiteral("Variation %1").arg(nr);
    }

    const QString source2 = sourceVariationName.trimmed();
    struct Request
    {
        SceneElement *element = nullptr;
        QObject *requestElement = nullptr;
        QString character;
        QString text;
        QVector<QTextLayout::FormatRange> textFormats;
    };

    QList<Request> requests;

    Screenplay *screenplay = ScriteDocument::instance()->screenplay();

    const QList<Scene *> scenes = this->scenesOf(sceneIndexes);
    for (Scene *scene : scenes) {
        const int sceneElementIndex = screenplay->firstIndexOfScene(scene);
        ScreenplayElement *screenplayElement =
                sceneElementIndex >= 0 ? screenplay->elementAt(sceneElementIndex) : nullptr;

        for (int j = 0; j < scene->elementCount(); j++) {
            SceneElement *para = scene->elementAt(j);
            if (para->type() != SceneElement::Dialogue
                || !this->isSpokenBy(scene, para, characterNames))
                continue;

            const QList<SceneElement *> run = scene->findCharacterDialogueRun(para);
            const QString speaker = run.isEmpty()
                    ? QString()
                    : run.first()->text().section(QLatin1Char('('), 0, 0).trimmed();

            const QList<SceneElementTextVariation> variations = para->variations();
            for (const SceneElementTextVariation &variation : std::as_const(variations)) {
                if (variation.text().trimmed().isEmpty()
                    || variation.name().compare(source2, Qt::CaseInsensitive) != 0)
                    continue;

                Request request;
                request.element = para;
                request.requestElement = screenplayElement != nullptr
                        ? static_cast<QObject *>(screenplayElement)
                        : static_cast<QObject *>(para);
                request.character = speaker;
                request.text = variation.text();
                request.textFormats = variation.textFormats();
                requests.append(request);
                break;
            }
        }
    }

    if (requests.isEmpty()) {
        const QString where = sceneIndexes.isEmpty() && characterNames.isEmpty()
                ? QStringLiteral("in the document")
                : QStringLiteral("in the chosen scenes and characters");
        if (source2.isEmpty())
            m_errorReport->setErrorMessage(
                    QStringLiteral("No dialogue paragraph was found %1.").arg(where));
        else
            m_errorReport->setErrorMessage(QStringLiteral("No dialogue paragraph %1 has a "
                                                          "variation called %2.")
                                                   .arg(where, source2));
        return 0;
    }

    QString error;
    if (!vari->initRun(&error)) {
        m_errorReport->setErrorMessage(error.isEmpty()
                                               ? QStringLiteral("The variation interface could "
                                                                "not be initialised.")
                                               : error);
        return 0;
    }

    this->beginOperation(variationInterface);

    m_createdCount = 0;
    m_failedCount = 0;
    m_cancelledCount = 0;
    m_firstChangedSceneIndex = -1;

    UndoHub::beginMacro(QStringLiteral("Creating dialogue variations: ") + name2);

    m_progressReport->start();
    m_progressReport->setProgressStepFromCount(requests.count());
    m_progressReport->setProgressText(QStringLiteral("Creating dialogue variation: ") + name2);

    for (const Request &request : std::as_const(requests)) {
        const int requestId = vari->requestVariation(request.text, name2, request.requestElement,
                                                     request.character);
        if (requestId < 0) {
            m_errorReport->addWarning(QStringLiteral("%1 refused a request to create a "
                                                     "dialogue variation.")
                                              .arg(vari->title()));
            ++m_failedCount;
            continue;
        }

        PendingRequest pending;
        pending.requestId = requestId;
        pending.variationName = name2;
        pending.textFormats = request.textFormats;
        pending.element = request.element;
        m_pendingRequests.append(pending);
        ++m_requestsPending;
    }

    if (m_requestsPending == 0) {
        m_errorReport->setErrorMessage(QStringLiteral("Dialogue variations could not be requested "
                                                      "from %1.")
                                               .arg(vari->title()));
        UndoHub::endMacro();
        this->finishOperation();
        return 0;
    }

    if (!vari->beginRun(&error)) {
        m_errorReport->setErrorMessage(
                error.isEmpty()
                        ? QStringLiteral("Dialogue variations could not be requested from %1.")
                                  .arg(vari->title())
                        : error);
        UndoHub::endMacro();
        this->finishOperation();
        return 0;
    }

    return m_requestsPending;
}

QList<Scene *> DialogueVariations::scenesOf(const QList<int> &sceneIndexes) const
{
    QList<Scene *> scenes;

    if (sceneIndexes.isEmpty()) {
        Structure *structure = ScriteDocument::instance()->structure();
        for (int i = 0; i < structure->elementCount(); i++) {
            Scene *scene = structure->elementAt(i)->scene();
            if (scene != nullptr)
                scenes.append(scene);
        }
    } else {
        Screenplay *screenplay = ScriteDocument::instance()->screenplay();
        for (const int sceneIndex : sceneIndexes) {
            ScreenplayElement *element = screenplay->elementAt(sceneIndex);
            Scene *scene = element != nullptr ? element->scene() : nullptr;
            if (scene != nullptr && !scenes.contains(scene))
                scenes.append(scene);
        }
    }

    return scenes;
}

bool DialogueVariations::isSpokenBy(Scene *scene, SceneElement *para,
                                    const QStringList &characterNames) const
{
    if (characterNames.isEmpty())
        return true;

    const QList<SceneElement *> run = scene->findCharacterDialogueRun(para);
    if (run.isEmpty())
        return false;

    const QString name = run.first()->text().section(QLatin1Char('('), 0, 0).trimmed();
    for (const QString &characterName : characterNames) {
        if (name.compare(characterName.trimmed(), Qt::CaseInsensitive) == 0)
            return true;
    }

    return false;
}

int DialogueVariations::removeDialogueVariations(const QString &variationName,
                                                 const QList<int> &sceneIndexes,
                                                 const QStringList &characterNames)
{
    if (m_activeInterface != nullptr) {
        m_errorReport->setErrorMessage(
                QStringLiteral("Another create or remove dialogue variations operation is in "
                               "progress."));
        return 0;
    }

    m_errorReport->clear();

    const QString name2 = variationName.trimmed();
    if (name2.isEmpty()
        || name2.compare(SceneElementTextVariation::defaultName, Qt::CaseInsensitive) == 0) {
        m_errorReport->setErrorMessage(QStringLiteral("The %1 variation cannot be removed.")
                                               .arg(this->defaultVariation()));
        return 0;
    }

    QList<SceneElement *> paragraphs;

    const QList<Scene *> scenes = this->scenesOf(sceneIndexes);
    for (Scene *scene : scenes) {
        for (int j = 0; j < scene->elementCount(); j++) {
            SceneElement *para = scene->elementAt(j);
            if (para->hasVariation(name2) && this->isSpokenBy(scene, para, characterNames))
                paragraphs.append(para);
        }
    }

    if (paragraphs.isEmpty()) {
        m_errorReport->setErrorMessage(
                QStringLiteral("No element has a variation called %1.").arg(name2));
        return 0;
    }

    UndoHub::beginMacro(QStringLiteral("Removing dialogue variations: ") + name2);

    m_firstChangedSceneIndex = -1;

    m_progressReport->start();
    m_progressReport->setProgressStepFromCount(paragraphs.count());
    m_progressReport->setProgressText(QStringLiteral("Removing dialogue variation: ") + name2);

    for (SceneElement *para : std::as_const(paragraphs)) {
        if (para->hasVariation(name2)) {
            para->removeVariation(name2);
            this->trackChangedScene(para);
        }
        m_progressReport->tick();
    }

    UndoHub::endMacro();
    this->finishOperation();

    emit dialogueVariationsRemoved(name2, paragraphs.count(), m_firstChangedSceneIndex);

    return paragraphs.count();
}

int DialogueVariations::renameDialogueVariations(const QString &fromName, const QString &toName)
{
    if (m_activeInterface != nullptr) {
        m_errorReport->setErrorMessage(
                QStringLiteral("Another create or remove dialogue variations operation is in "
                               "progress."));
        return 0;
    }

    m_errorReport->clear();

    const QString from2 = fromName.trimmed();
    const QString to2 = toName.trimmed();
    if (from2.isEmpty() || to2.isEmpty()
        || from2.compare(SceneElementTextVariation::defaultName, Qt::CaseInsensitive) == 0
        || to2.compare(SceneElementTextVariation::defaultName, Qt::CaseInsensitive) == 0) {
        m_errorReport->setErrorMessage(
                QStringLiteral("A variation must be renamed to another, non-empty name."));
        return 0;
    }

    Structure *structure = ScriteDocument::instance()->structure();
    QList<SceneElement *> paragraphs;

    for (int i = 0; i < structure->elementCount(); i++) {
        Scene *scene = structure->elementAt(i)->scene();
        if (scene == nullptr)
            continue;

        for (int j = 0; j < scene->elementCount(); j++) {
            SceneElement *para = scene->elementAt(j);
            if (para->hasVariation(from2) && !para->hasVariation(to2))
                paragraphs.append(para);
        }
    }

    if (paragraphs.isEmpty()) {
        m_errorReport->setErrorMessage(
                QStringLiteral("No element has a variation called %1.").arg(from2));
        return 0;
    }

    UndoHub::beginMacro(QStringLiteral("Renaming dialogue variations: ") + from2
                        + QStringLiteral(" to ") + to2);

    m_progressReport->start();
    m_progressReport->setProgressStepFromCount(paragraphs.count());
    m_progressReport->setProgressText(QStringLiteral("Renaming dialogue variation: ") + from2);

    for (SceneElement *para : std::as_const(paragraphs)) {
        para->renameVariation(from2, to2);
        m_progressReport->tick();
    }

    UndoHub::endMacro();
    this->finishOperation();

    return paragraphs.count();
}

void DialogueVariations::abort()
{
    if (m_activeInterface == nullptr || m_pendingRequests.isEmpty())
        return;

    IDialogueVariation *vari = qobject_cast<IDialogueVariation *>(m_activeInterface);

    m_aborted = true;
    if (vari != nullptr) {
        for (const PendingRequest &pending : std::as_const(m_pendingRequests))
            vari->cancelRequest(pending.requestId);
    }

    // The results of the cancelled requests arrive synchronously, and the last of them could
    // already have ended the macro and the operation.
    if (m_requestsPending > 0) {
        const QString variationName = m_pendingRequests.first().variationName;
        m_cancelledCount += m_requestsPending;

        UndoHub::endMacro();
        this->finishOperation();

        emit dialogueVariationsCreated(variationName, m_createdCount, m_failedCount,
                                       m_cancelledCount, m_firstChangedSceneIndex);
    }
}

void DialogueVariations::beginOperation(QObject *variationInterface)
{
    m_activeInterface = variationInterface;

    QObject::connect(variationInterface,
                     SIGNAL(variationResult(int, QString, QString, QString, const QObject *)), this,
                     SLOT(onVariationResult(int, QString, QString, QString, const QObject *)),
                     Qt::UniqueConnection);
}

void DialogueVariations::trackChangedScene(SceneElement *para)
{
    Scene *scene = para->scene();
    if (scene == nullptr)
        return;

    const int index = ScriteDocument::instance()->screenplay()->firstIndexOfScene(scene);
    if (index >= 0 && (m_firstChangedSceneIndex < 0 || index < m_firstChangedSceneIndex))
        m_firstChangedSceneIndex = index;
}

void DialogueVariations::finishOperation()
{
    if (m_activeInterface != nullptr) {
        IDialogueVariation *vari = qobject_cast<IDialogueVariation *>(m_activeInterface);
        if (vari != nullptr) {
            QString error;
            vari->finishRun(&error);
            if (!error.isEmpty())
                m_errorReport->addWarning(error);
        }
    }

    if (m_activeInterface != nullptr) {
        QObject::disconnect(
                m_activeInterface,
                SIGNAL(variationResult(int, QString, QString, QString, const QObject *)), this,
                SLOT(onVariationResult(int, QString, QString, QString, const QObject *)));
    }

    m_activeInterface = nullptr;
    m_pendingRequests.clear();
    m_requestsPending = 0;
    m_aborted = false;

    m_progressReport->finish();
}

void DialogueVariations::onVariationResult(int requestId, const QString &variation,
                                           const QString &inText, const QString &variationName,
                                           const QObject *sceneElement)
{
    Q_UNUSED(inText)
    Q_UNUSED(variationName)

    if (m_requestsPending <= 0)
        return;

    // Request ids are unique within the interface instance, so matching the element that carried
    // the request is unnecessary; an element deleted mid-run must not wedge the operation.
    int index = -1;
    for (int i = 0; i < m_pendingRequests.count(); i++) {
        if (m_pendingRequests.at(i).requestId == requestId) {
            index = i;
            break;
        }
    }

    if (index < 0)
        return;

    const PendingRequest pending = m_pendingRequests.takeAt(index);
    --m_requestsPending;
    const bool lastRequest = m_requestsPending <= 0;

    if (m_aborted) {
        ++m_cancelledCount;
    } else {
        if (pending.element == nullptr) {
            m_errorReport->addWarning(QStringLiteral("A dialogue whose variation was requested "
                                                     "no longer exists."));
            ++m_failedCount;
        } else if (variation.trimmed().isEmpty()) {
            m_errorReport->addWarning(QStringLiteral("A variation for a dialogue paragraph "
                                                     "could not be generated."));
            ++m_failedCount;
        } else {
            pending.element->addVariationWithFormats(pending.variationName, variation,
                                                     pending.textFormats);
            pending.element->setVariationName(pending.variationName);
            this->trackChangedScene(pending.element);
            ++m_createdCount;
        }
    }

    m_progressReport->tick();

    if (!lastRequest) {
        IDialogueVariation *vari = qobject_cast<IDialogueVariation *>(m_activeInterface);
        const QString status = vari != nullptr ? vari->statusReport() : QString();
        if (!status.isEmpty())
            m_progressReport->setProgressText(QStringLiteral("Creating dialogue variation: ")
                                              + pending.variationName + QStringLiteral("\n")
                                              + status);
    }

    if (lastRequest) {
        const bool aborted = m_aborted;
        const QString variationName2 = pending.variationName;

        UndoHub::endMacro();
        this->finishOperation();

        emit dialogueVariationsCreated(variationName2, m_createdCount, m_failedCount,
                                       m_cancelledCount, m_firstChangedSceneIndex);

        if (!aborted) {
            // The structure's variation-name list is refreshed on a 0-ms timer, so the switch
            // has to wait for that to happen.
            Structure *structure = ScriteDocument::instance()->structure();
            QTimer::singleShot(250, structure, [structure, variationName2]() {
                structure->switchSceneElementVariation(variationName2);
            });
        }
    }
}
