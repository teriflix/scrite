/****************************************************************************
**
** Copyright (C) 2020 Prashanth N Udupa
** Author: Prashanth N Udupa (prashanth@scrite.io,
**                            prashanth.udupa@gmail.com,
**                            prashanth@vcreatelogic.com)
**
** This code is distributed under GPL v3. Complete text of the license
** can be found here: https://www.gnu.org/licenses/gpl-3.0.txt
**
** This file is provided AS IS with NO WARRANTY OF ANY KIND, INCLUDING THE
** WARRANTY OF DESIGN, MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE.
**
****************************************************************************/

#include "user.h"
#include "utils.h"
#include "form.h"
#include "notes.h"
#include "scene.h"
#include "undoredo.h"
#include "structure.h"
#include "screenplay.h"
#include "application.h"
#include "timeprofiler.h"
#include "odtexporter.h"
#include "deltadocument.h"
#include "scritedocument.h"
#include "screenplaytextdocument.h"

#include <QSet>
#include <QTextTable>
#include <QUuid>

#include <limits>
#include <algorithm>

typedef QHash<QString, Note *> IdNoteMapType;
Q_GLOBAL_STATIC(IdNoteMapType, GlobalIdNoteMap)

Note *Note::findById(const QString &id)
{
    return ::GlobalIdNoteMap->value(id);
}

Note::Note(QObject *parent) : QObject(parent), m_form(this, "form")
{
    connect(this, &Note::typeChanged, this, &Note::noteModified);
    connect(this, &Note::titleChanged, this, &Note::noteModified);
    connect(this, &Note::summaryChanged, this, &Note::noteModified);
    connect(this, &Note::contentChanged, this, &Note::noteModified);
    connect(this, &Note::formDataChanged, this, &Note::noteModified);

    connect(this, &Note::typeChanged, this, &Note::invalidatePreview);
    connect(this, &Note::summaryChanged, this, &Note::invalidatePreview);
    connect(this, &Note::contentChanged, this, &Note::invalidatePreview);
    connect(this, &Note::markdownContentChanged, this, &Note::invalidatePreview);

    connect(m_attachments, &Attachments::attachmentsModified, this, &Note::noteModified);

    connect(this, &Note::titleChanged, this, &Note::pathChanged);

    Notes *notes = qobject_cast<Notes *>(this->parent());
    ;
    if (notes != nullptr)
        connect(notes, &Notes::titleChanged, this, &Note::pathChanged);

    NoteListModel::instance()->addNote(this);
}

Note::~Note()
{
    // Gives back the form requested in setFormId(). On shutdown, m_form is already null by the time
    // notes are destroyed, because ScriteDocument::reset() creates Forms before Structure, and so
    // forms are destroyed first. Keep that order, or this would call into a ScriteDocument that is
    // being destroyed.
    if (m_form.data() != nullptr)
        ScriteDocument::instance()->releaseForm(m_form.data());

    ::GlobalIdNoteMap->remove(m_id);
    NoteListModel::instance()->removeNote(this);

    emit aboutToDelete(this);
}

Notes *Note::notes() const
{
    return qobject_cast<Notes *>(this->parent());
}

QString Note::id() const
{
    if (m_id.isEmpty()) {
        Note *that = const_cast<Note *>(this);
        that->m_id = QUuid::createUuid().toString();
        ::GlobalIdNoteMap->insert(m_id, that);
    }

    return m_id;
}

QString Note::path() const
{
    const Notes *notes = this->notes();
    if (notes != nullptr)
        return notes->title() + QStringLiteral(" » ") + this->title();

    return this->title();
}

QString Note::elidedPath() const
{
    const Notes *notes = this->notes();
    if (notes != nullptr)
        return notes->elidedTitle() + QStringLiteral(" » ") + this->title();

    return this->title();
}

bool Note::isSingleton() const
{
    return m_form != nullptr && m_form->isSingleton();
}

void Note::setPreferPlainTextUi(bool val)
{
    if (m_preferPlainTextUi == val)
        return;

    m_preferPlainTextUi = val;
    emit preferPlainTextUiChanged();
}

void Note::setMarkdownContent(bool val)
{
    if (m_markdownContent == val)
        return;

    m_markdownContent = val;
    emit markdownContentChanged();
}

void Note::setId(const QString &val)
{
    if (m_id == val || !m_id.isEmpty())
        return;

    m_id = val;
    ::GlobalIdNoteMap->insert(m_id, this);
    emit idChanged();
}

void Note::setType(Type val)
{
    if (m_type == val)
        return;

    m_type = val;
    emit typeChanged();
}

void Note::setForm(Form *val)
{
    if (m_form == val)
        return;

    if (!m_form.isNull())
        ScriteDocument::instance()->releaseForm(m_form);

    m_form = val;

    if (!m_form.isNull()) {
        if (m_title.isEmpty())
            this->setTitle(m_form->title());
        if (m_summary.isEmpty())
            this->setSummary(m_form->subtitle());

        if (m_formData.isEmpty()) {
            m_formData = m_form->formDataTemplate();
            emit formDataChanged();
        }

        if (m_summary.isEmpty()) {
            QStringList questions;
            const QList<FormQuestion *> formQuestions = m_form->questionsModel()->list();
            for (const FormQuestion *formQuestion : formQuestions)
                questions << formQuestion->questionText();

            m_summary = QStringLiteral("Form with ") + QString::number(questions.size())
                    + QStringLiteral(" question(s). ");
            m_autoSummaryText = true;
            emit summaryChanged();
        }

        User::instance()->logActivity2(
                QStringLiteral("notebookform"),
                QJsonObject({ { QStringLiteral("id"), m_form->id() },
                              { QStringLiteral("name"), m_form->title() } }));
    } else {
        if (!m_formData.isEmpty()) {
            m_formData = QJsonObject();
            emit formDataChanged();
        }
    }

    emit formChanged();
}

void Note::setCreator(const QString &creator)
{
    // Can be changed only once.
    if (m_creator == QString(SCRITE_QML_URI) && m_creator != creator) {
        m_creator = creator;
        emit creatorChanged();
    }
}

void Note::resetForm()
{
    m_form = nullptr;
    emit formChanged();
}

void Note::setTitle(const QString &val)
{
    if (m_title == val)
        return;

    m_title = val;
    emit titleChanged();
}

void Note::setSummary(const QString &val)
{
    if (m_summary == val)
        return;

    m_summary = val;
    m_autoSummaryText = false;
    emit summaryChanged();
}

QString Note::preview() const
{
    if (m_previewDirty) {
        m_preview = this->composePreview();
        m_previewDirty = false;
    }

    return m_preview;
}

void Note::invalidatePreview()
{
    if (m_deltaDocument != nullptr)
        m_deltaDocument->setContent(m_content);

    m_previewDirty = true;
    emit previewChanged();
}

QString Note::composePreview() const
{
    if (m_type != TextNoteType)
        return m_summary;

    if (m_content.isString())
        return Note::truncatePreview(m_content.toString());

    if (!m_content.isObject())
        return QString();

    if (m_deltaDocument == nullptr) {
        Note *that = const_cast<Note *>(this);
        m_deltaDocument = new DeltaDocument(that);
        connect(m_deltaDocument, &DeltaDocument::plainTextChanged, that, &Note::invalidatePreview);
        m_deltaDocument->setContent(m_content);
    }

    return Note::truncatePreview(m_deltaDocument->plainText());
}

QString Note::truncatePreview(const QString &text)
{
    const int maxLength = 256;
    if (text.length() <= maxLength)
        return text;

    // Cut at a line boundary, so that markdown syntax is not split in the middle of a line.
    QString ret = text.left(maxLength);
    const int lineEnd = ret.lastIndexOf(QLatin1Char('\n'));
    if (lineEnd > 0)
        ret = ret.left(lineEnd);

    return ret;
}

void Note::setContent(const QJsonValue &val)
{
    if (m_content == val)
        return;

    m_content = val;
    emit contentChanged();
}

void Note::setColor(const QColor &val)
{
    if (m_color == val)
        return;

    ObjectPropertyInfo *info = ObjectPropertyInfo::get(this, "color");
    QScopedPointer<PushObjectPropertyUndoCommand> cmd;
    if (!info->isLocked())
        cmd.reset(new PushObjectPropertyUndoCommand(this, info->property));

    m_color = val;
    emit colorChanged();
}

void Note::setFormId(const QString &val)
{
    QString val2 = val;
    Form *form = ScriteDocument::instance()->requestForm(val2);
    if (form == nullptr)
        val2.clear();

    if (m_formId == val2)
        return;

    m_formId = val2;
    emit formIdChanged();

    this->setForm(form);
}

void Note::setFormData(const QJsonObject &val)
{
    if (m_formData == val)
        return;

    m_formData = val;
    emit formDataChanged();
}

void Note::setFormData(const QString &key, const QJsonValue &value)
{
    if (value == m_formData.value(key))
        return;

    m_formData.insert(key, value);
    emit formDataChanged();
}

QJsonValue Note::getFormData(const QString &key) const
{
    return m_formData.value(key);
}

void Note::setUserData(const QJsonValue &val)
{
    if (m_userData == val)
        return;

    m_userData = val;
    emit userDataChanged();
}

void Note::prepareForSerialization()
{
    if (!m_form.isNull())
        m_form->validateFormData(m_formData);
}

void Note::serializeToJson(QJsonObject &json) const
{
    json.insert(QStringLiteral("id"), this->id());
    json.insert(QStringLiteral("creator"), m_creator);

    const QMetaObject *mo = &Note::staticMetaObject;
    const QMetaEnum typeEnum = mo->enumerator(mo->indexOfEnumerator("Type"));
    json.insert(QStringLiteral("type"), typeEnum.valueToKey(m_type));

    if (m_type == FormNoteType)
        json.insert(QStringLiteral("formId"), m_formId);
}

void Note::deserializeFromJson(const QJsonObject &json)
{
    this->setId(json.value(QStringLiteral("id")).toString());
    this->setCreator(json.value(QStringLiteral("creator")).toString());

    /**
     * Previously type should be stored as Text, Form etc.
     * From now on, it will be stored as TextNoteType, FormNoteType -- so that we
     * can match the Type enum exactly. For this reason, we have to append 'NoteType'
     * if we read type attribute from previous versions.
     */
    const QString noteTypeSuffix = QStringLiteral("NoteType");
    QString typeStr = json.value(QStringLiteral("type")).toString();
    if (!typeStr.endsWith(noteTypeSuffix))
        typeStr += noteTypeSuffix;

    const QMetaObject *mo = &Note::staticMetaObject;
    const QMetaEnum typeEnum = mo->enumerator(mo->indexOfEnumerator("Type"));

    bool ok = false;
    const int type = typeEnum.keyToValue(qPrintable(typeStr), &ok);
    if (ok)
        this->setType(Type(type));
    else
        this->setType(TextNoteType);

    if (m_type == FormNoteType)
        this->setFormId(json.value(QStringLiteral("formId")).toString());
}

void Note::write(QTextCursor &cursor, const WriteOptions &options) const
{
    QTextDocument *document = cursor.document();
    document->setProperty("#notesWritten", document->property("#notesWritten").toInt() + 1);

    if (options.includePath) {
        // Bordered banner with the path of this note. The page break is set on the banner, because
        // the first block of the note that follows resets its own format.
        QTextFrame *frame = cursor.currentFrame();

        QTextTableFormat bannerFormat;
        bannerFormat.setBorder(1);
        bannerFormat.setBorderStyle(QTextFrameFormat::BorderStyle_Solid);
        bannerFormat.setBorderBrush(Qt::black);
        bannerFormat.setCellPadding(4);
        if (options.startOnNewPage)
            bannerFormat.setPageBreakPolicy(QTextFormat::PageBreak_AlwaysBefore);

        QTextCharFormat bannerCharFormat;
        bannerCharFormat.setFontPointSize(cursor.document()->defaultFont().pointSizeF() * 0.7);

        QTextTable *banner = cursor.insertTable(1, 1, bannerFormat);
        cursor = banner->cellAt(0, 0).firstCursorPosition();
        cursor.insertText(this->path(), bannerCharFormat);

        // ODT writer ignores page breaks on tables. The marker is turned into a page break when the
        // ODT content is polished by the report generator.
        const QString pageBreakMarker = OdtUtils::pageBreakMarker(cursor.document());
        if (options.startOnNewPage && !pageBreakMarker.isEmpty())
            cursor.insertText(pageBreakMarker, bannerCharFormat);
        cursor = frame->lastCursorPosition();
    }

    bool insertBlock = !cursor.block().text().isEmpty();

    if (this->type() == TextNoteType && this->isPreferPlainTextUi() && this->hasMarkdownContent()) {
        if (insertBlock) {
            QTextBlockFormat blockFormat;
            blockFormat.setIndent(0);
            QTextCharFormat charFormat;
            charFormat.setFontWeight(QFont::Normal);
            cursor.insertBlock(blockFormat, charFormat);
        }

        cursor.insertMarkdown(this->content().toString(), QTextDocument::MarkdownDialectGitHub);

        return;
    }

    if (options.includeTitle) {
        QTextBlockFormat headingBlockFormat;
        headingBlockFormat.setTopMargin(10);
        headingBlockFormat.setHeadingLevel(options.titleHeadingLevel);

        QTextCharFormat headingCharFormat;
        headingCharFormat.setFontWeight(QFont::Bold);
        headingCharFormat.setFontPointSize(
                ScreenplayTextDocument::headingFontPointSize(options.titleHeadingLevel));
        headingBlockFormat.setTopMargin(headingCharFormat.fontPointSize() / 2);

        if (insertBlock) {
            cursor.insertBlock(headingBlockFormat, headingCharFormat);
        } else {
            cursor.setBlockFormat(headingBlockFormat);
            cursor.setBlockCharFormat(headingCharFormat);
        }

        cursor.insertText(m_title);
        insertBlock = true;
    }

    if (options.includeSummary && !m_autoSummaryText) {
        QTextBlockFormat summaryBlockFormat;
        summaryBlockFormat.setIndent(1);

        QTextCharFormat summaryCharFormat;
        summaryCharFormat.setFontWeight(QFont::Normal);

        if (insertBlock) {
            cursor.insertBlock(summaryBlockFormat, summaryCharFormat);
        } else {
            cursor.setBlockFormat(summaryBlockFormat);
            cursor.setBlockCharFormat(summaryCharFormat);
        }

        cursor.insertText(m_summary);
        insertBlock = true;
    }

    if (m_type == TextNoteType) {
        QTextBlockFormat contentBlockFormat;
        contentBlockFormat.setIndent(0);

        QTextCharFormat contentCharFormat;
        contentCharFormat.setFontWeight(QFont::Normal);

        if (insertBlock) {
            cursor.insertBlock(contentBlockFormat, contentCharFormat);
        } else {
            cursor.setBlockFormat(contentBlockFormat);
            cursor.setBlockCharFormat(contentCharFormat);
        }

        if (m_content.isString())
            cursor.insertText(m_content.toString());
        else {
            const DeltaDocument::ResolveResult result =
                    DeltaDocument::blockingResolve(m_content.toObject());
            if (!result.htmlText.isEmpty())
                cursor.insertHtml(result.htmlText);
        }
    } else if (m_type == FormNoteType) {
        if (m_form != nullptr) {
            for (int i = 0; i < m_form->questionCount(); i++) {
                const FormQuestion *question = m_form->questionAt(i);
                const QString answer = m_formData.value(question->id()).toString();

                if (options.includeAnsweredFormQuestionsOnly && answer.isEmpty())
                    continue;

                QTextDocument qdoc;
                qdoc.setHtml(question->questionText());

                QTextBlockFormat questionBlockFormat;
                questionBlockFormat.setTopMargin(8);

                QTextCharFormat questionCharFormat;
                questionCharFormat.setFontWeight(QFont::Bold);
                cursor.insertBlock(questionBlockFormat, questionCharFormat);
                cursor.insertText(question->number() + QLatin1String(". ")
                                  + qdoc.toPlainText().trimmed());

                if (options.includeFormAnswerHints && !question->answerHint().isEmpty()) {
                    QTextBlockFormat answerHintBlockFormat;
                    answerHintBlockFormat.setTopMargin(5);
                    answerHintBlockFormat.setIndent(2);
                    QTextCharFormat answerHintCharFormat;
                    answerHintCharFormat.setFontWeight(QFont::Normal);
                    answerHintCharFormat.setFontItalic(true);
                    cursor.insertBlock(answerHintBlockFormat, answerHintCharFormat);
                    cursor.insertText(question->answerHint().trimmed());
                }

                QTextBlockFormat answerBlockFormat;
                answerBlockFormat.setTopMargin(5);
                answerBlockFormat.setIndent(1);
                QTextCharFormat answerCharFormat;
                answerCharFormat.setFontWeight(QFont::Normal);
                answerCharFormat.setFontItalic(false);
                cursor.insertBlock(answerBlockFormat, answerCharFormat);
                cursor.insertText(answer.trimmed());
            }
        }
    } else if (m_type == CheckListNoteType) {
        const QJsonArray checkListItems = m_content.toArray();
        if (!checkListItems.isEmpty()) {
            QTextFrame *frame = cursor.currentFrame();

            QTextTableFormat tableFormat;
            tableFormat.setBorderCollapse(true);
            tableFormat.setCellPadding(1);
            tableFormat.setCellSpacing(1);
            tableFormat.setBorder(0);

            const QUrl checkedUrl(QStringLiteral("checklist://checked.png"));
            const QUrl uncheckedUrl(QStringLiteral("checklist://unchecked.png"));

            // Ensure that we have infact included checked and unchecked as resources
            [=]() {
                QTextDocument *doc = cursor.document();

                QVariant checkedIcon = doc->resource(QTextDocument::ImageResource, checkedUrl);
                QVariant uncheckedIcon = doc->resource(QTextDocument::ImageResource, uncheckedUrl);

                if (checkedIcon.isNull() || !checkedIcon.isValid()
                    || checkedIcon.userType() != QMetaType::QImage) {
                    QImage image(QStringLiteral(":/icons/reports/checklistitem_checked.png"));
                    doc->addResource(QTextDocument::ImageResource, checkedUrl, image);
                }

                if (uncheckedIcon.isNull() || !uncheckedIcon.isValid()
                    || uncheckedIcon.userType() != QMetaType::QImage) {
                    QImage image(QStringLiteral(":/icons/reports/checklistitem_unchecked.png"));
                    doc->addResource(QTextDocument::ImageResource, uncheckedUrl, image);
                }
            }();

            QTextTable *table = cursor.insertTable(checkListItems.size(), 2, tableFormat);

            const QFontMetricsF defaultFontMetrics(cursor.document()->defaultFont());

            for (int row = 0; row < checkListItems.size(); row++) {
                const QJsonObject checkListItemObj = checkListItems.at(row).toObject();
                const QString text = checkListItemObj.value(QStringLiteral("_text")).toString();
                const bool checked = checkListItemObj.value(QStringLiteral("_checked")).toBool();

                QTextImageFormat image;
                image.setWidth(defaultFontMetrics.height());
                image.setHeight(defaultFontMetrics.height());
                cursor = table->cellAt(row, 0).firstCursorPosition();
                if (checked)
                    image.setName(checkedUrl.toString());
                else
                    image.setName(uncheckedUrl.toString());
                cursor.insertImage(image);

                cursor = table->cellAt(row, 1).firstCursorPosition();
                cursor.insertText(text);
            }

            cursor = frame->lastCursorPosition();
        }
    }
}

void Note::renameCharacter(const QString &from, const QString &to)
{
    {
        int nrReplacements = 0;
        const QString newTitle =
                Utils::SMath::replaceCharacterName(from, to, m_title, &nrReplacements);
        if (nrReplacements > 0) {
            m_title = newTitle;
            emit titleChanged();
        }
    }

    if (m_content.isString()) {
        int nrReplacements = 0;
        const QString newContent =
                Utils::SMath::replaceCharacterName(from, to, m_content.toString(), &nrReplacements);
        if (nrReplacements > 0) {
            m_content = newContent;
            emit contentChanged();
        }
    }

    {
        bool formDataModified = false;
        QJsonObject::iterator it = m_formData.begin();
        QJsonObject::iterator end = m_formData.end();
        while (it != end) {
            int nrReplacements = 0;
            const QString newValue = Utils::SMath::replaceCharacterName(
                    from, to, it.value().toString(), &nrReplacements);
            if (nrReplacements > 0) {
                it.value() = newValue;
                formDataModified = true;
            }
            ++it;
        }

        if (formDataModified)
            emit formDataChanged();
    }
}

///////////////////////////////////////////////////////////////////////////////

class RemoveNoteUndoCommand : public QUndoCommand
{
public:
    explicit RemoveNoteUndoCommand(Notes *notes, Note *note)
        : QUndoCommand(), m_note(note), m_notes(notes)
    {
        m_connection1 = QObject::connect(m_notes, &Notes::aboutToDelete, m_notes, [=]() {
            m_notes = nullptr;
            this->setObsolete(true);
        });
        m_connection2 =
                QObject::connect(m_note, &Note::aboutToDelete, m_note, [=]() { m_note = nullptr; });
    }
    ~RemoveNoteUndoCommand() override
    {
        QObject::disconnect(m_connection1);
        QObject::disconnect(m_connection2);
    }

    static QPointer<Note> noteCurrentlyBeingRemoved;

    int id() const override { return UndoStack::RemoveNoteCommandID; }

    void redo() override
    {
        if (m_note == nullptr || m_notes == nullptr) {
            this->setObsolete(true);
            return;
        }

        m_noteData = QObjectSerializer::toJson(m_note);
        noteCurrentlyBeingRemoved = m_note;
        QObject::disconnect(m_connection2);
        m_connection2 = QMetaObject::Connection();
        m_notes->removeNote(m_note);
        noteCurrentlyBeingRemoved = nullptr;
    }
    void undo() override
    {
        if (m_notes == nullptr) {
            this->setObsolete(true);
            return;
        }

        m_note = new Note(m_notes);
        m_connection2 = QObject::connect(m_note, &Note::aboutToDelete, m_note, [=]() {
            m_note = nullptr;
            m_connection2 = QMetaObject::Connection();
        });
        QObjectSerializer::fromJson(m_noteData, m_note);
        m_notes->addNote(m_note);
    }

private:
    Note *m_note = nullptr;
    Notes *m_notes = nullptr;
    QJsonObject m_noteData;
    QMetaObject::Connection m_connection1;
    QMetaObject::Connection m_connection2;
};

QPointer<Note> RemoveNoteUndoCommand::noteCurrentlyBeingRemoved;

typedef QHash<QString, Notes *> IdNotesMapType;
Q_GLOBAL_STATIC(IdNotesMapType, GlobalIdNotesMap)

Notes *Notes::findById(const QString &id)
{
    return ::GlobalIdNotesMap->value(id);
}

Notes::Notes(QObject *parent) : QObjectListModel<Note *>(parent)
{
    connect(this, &Notes::objectCountChanged, this, &Notes::noteCountChanged);
    connect(this, &Notes::noteCountChanged, this, &Notes::notesModified);
    connect(this, &Notes::noteCountChanged, this, &Notes::updateSingletonNotes);
    connect(m_kvStore, &NotesKVStore::storeModified, this, &Notes::notesModified);

    m_compatibleFormType = Form::GeneralForm;

    if (parent != nullptr) {
        const QMetaObject *pmo = parent->metaObject();
        if (pmo->inherits(&Structure::staticMetaObject)) {
            m_ownerType = StructureOwner;
            m_compatibleFormType = Form::StoryForm;
        } else if (pmo->inherits(&ScreenplayElement::staticMetaObject)) {
            m_ownerType = BreakOwner;
            m_compatibleFormType = Form::SceneForm;

            ScreenplayElement *element = qobject_cast<ScreenplayElement *>(parent);
            connect(element, &ScreenplayElement::breakTypeChanged, this, &Notes::titleChanged);
            connect(element, &ScreenplayElement::breakTitleChanged, this, &Notes::titleChanged);
            connect(element, &ScreenplayElement::breakSubtitleChanged, this, &Notes::titleChanged);
        } else if (pmo->inherits(&Scene::staticMetaObject)) {
            m_ownerType = SceneOwner;
            m_compatibleFormType = Form::SceneForm;

            Scene *scene = (qobject_cast<Scene *>(parent));
            m_color = scene->color();
            connect(scene, &Scene::colorChanged, this, [=]() { this->setColor(scene->color()); });
            connect(scene->heading(), &SceneHeading::enabledChanged, this, &Notes::titleChanged);
            connect(scene->heading(), &SceneHeading::textChanged, this, &Notes::titleChanged);
        } else if (pmo->inherits(&Character::staticMetaObject)) {
            m_ownerType = CharacterOwner;
            m_compatibleFormType = Form::CharacterForm;

            Character *character = (qobject_cast<Character *>(parent));
            m_color = character->color();
            connect(character, &Character::colorChanged, this,
                    [=]() { this->setColor(character->color()); });
            connect(character, &Character::nameChanged, this, &Notes::titleChanged);
        } else if (pmo->inherits(&Relationship::staticMetaObject)) {
            m_ownerType = RelationshipOwner;
            m_compatibleFormType = Form::RelationshipForm;
        }
        /*else if(pmo->inherits(&Character::staticMetaObject))
            m_ownerType = CharacterOwner;
        else if(pmo->inherits(&Prop::staticMetaObject))
            m_ownerType = PropOwner;*/
        else {
            m_ownerType = LocationOwner;
            m_compatibleFormType = Form::LocationForm;
        }
    }
}

Notes::~Notes()
{
    ::GlobalIdNotesMap->remove(m_id);
    emit aboutToDelete(this);
}

Notes::OwnerType Notes::ownerType() const
{
    return m_ownerType;
}

Structure *Notes::structure() const
{
    return qobject_cast<Structure *>(this->owner());
}

ScreenplayElement *Notes::breakElement() const
{
    return qobject_cast<ScreenplayElement *>(this->owner());
}

Scene *Notes::scene() const
{
    return qobject_cast<Scene *>(this->owner());
}

Character *Notes::character() const
{
    return qobject_cast<Character *>(this->owner());
}

Relationship *Notes::relationship() const
{
    return qobject_cast<Relationship *>(this->owner());
}

QString Notes::id() const
{
    if (m_id.isEmpty()) {
        Notes *that = const_cast<Notes *>(this);
        that->m_id = QUuid::createUuid().toString();
        ::GlobalIdNotesMap->insert(m_id, that);
    }

    return m_id;
}

QString Notes::title() const
{
    return this->composeTitle(false);
}

QString Notes::elidedTitle() const
{
    return this->composeTitle(true);
}

QString Notes::composeTitle(bool elide) const
{
    auto elidedText = [elide](const QString &text, int length = 25) {
        if (!elide || text.length() < length)
            return text;
        return text.left(length - 4) + QString(" ...");
    };

    switch (m_ownerType) {
    case SceneOwner: {
        const Scene *scene = this->scene();
        const QList<int> idxList = scene->screenplayElementIndexList();
        return (idxList.isEmpty() ? QStringLiteral("[-1]: ")
                                  : QStringLiteral("[") + QString::number(idxList.first())
                                + QStringLiteral("]: "))
                + elidedText(scene->heading()->displayText());
    } break;
    case StructureOwner:
        return QStringLiteral("Story");
    case BreakOwner:
        return this->breakElement()->breakTitle() + QStringLiteral(": ")
                + elidedText(this->breakElement()->breakSubtitle());
    case CharacterOwner:
        return elidedText(this->character()->name(), 40);
    default:
        break;
    }

    return QStringLiteral("Notes");
}

QString Notes::summary() const
{
    switch (m_ownerType) {
    case SceneOwner: {
        const Scene *scene = this->scene();
        return scene->synopsis();
    } break;
    case BreakOwner:
        return this->breakElement()->breakSummary();
    case CharacterOwner:
        return QStringList({ this->character()->designation(), this->character()->gender(),
                             this->character()->age() })
                .join(QStringLiteral(", "));
    default:
        break;
    }

    return QString();
}

void Notes::setColor(const QColor &val)
{
    if (m_color == val)
        return;

    m_color = val;
    emit colorChanged();

    switch (m_ownerType) {
    case SceneOwner:
        this->scene()->setColor(val);
        break;
    case CharacterOwner:
        this->character()->setColor(val);
        break;
    default:
        break;
    }
}

Note *Notes::addTextNote(const QString &creator)
{
    Note *ptr = new Note(this);
    ptr->setType(Note::TextNoteType);
    ptr->setCreator(creator);
    this->addNote(ptr);
    return ptr;
}

Note *Notes::addFormNote(const QString &id, const QString &creator)
{
    Note *ptr = new Note(this);
    ptr->setType(Note::FormNoteType);
    ptr->setCreator(creator);
    ptr->setFormId(id);
    if (ptr->form() == nullptr) {
        delete ptr;
        return nullptr;
    }

    if (ptr->isSingleton()) {
        Note *other = this->findFirstFormNote(id);
        if (other != nullptr) {
            delete ptr;
            return other;
        }
    }

    this->addNote(ptr);
    return ptr;
}

Note *Notes::addCheckListNote(const QString &creator)
{
    Note *ptr = new Note(this);
    ptr->setType(Note::CheckListNoteType);
    ptr->setCreator(creator);
    this->addNote(ptr);
    return ptr;
}

void Notes::setId(const QString &val)
{
    if (m_id == val || !m_id.isEmpty())
        return;

    m_id = val;
    ::GlobalIdNotesMap->insert(m_id, this);
    emit idChanged();
}

void Notes::addNote(Note *ptr)
{
    if (ptr == nullptr || this->indexOf(ptr) >= 0)
        return;

    ptr->setParent(this);

    connect(ptr, &Note::aboutToDelete, this, &Notes::removeNote);
    connect(ptr, &Note::noteModified, this, &Notes::notesModified);

    this->append(ptr);
}

void Notes::setNotes(const QList<Note *> &list)
{
    if (!this->isEmpty())
        return;

    for (Note *ptr : list) {
        ptr->setParent(this);
        connect(ptr, &Note::aboutToDelete, this, &Notes::removeNote);
        connect(ptr, &Note::noteModified, this, &Notes::notesModified);
    }

    this->assign(list);
}

void Notes::moveNotes(Notes *target)
{
    if (target == nullptr)
        return;

    target->m_kvStore->merge(m_kvStore);
    m_kvStore->clear();

    if (this->isEmpty())
        return;

    QList<Note *> &list = this->list();
    while (!list.isEmpty())
        target->addNote(list.takeFirst());
}

void Notes::removeNote(Note *ptr)
{
    if (ptr == nullptr)
        return;

    const int index = this->indexOf(ptr);
    if (index < 0)
        return;

    disconnect(ptr, &Note::aboutToDelete, this, &Notes::removeNote);
    disconnect(ptr, &Note::noteModified, this, &Notes::notesModified);

    this->removeAt(index);

    if (UndoHub::active() && RemoveNoteUndoCommand::noteCurrentlyBeingRemoved.isNull())
        UndoHub::active()->push(new RemoveNoteUndoCommand(this, ptr));

    ptr->deleteLater();
}

Note *Notes::noteAt(int index) const
{
    return this->at(index);
}

void Notes::updateSingletonNotes()
{
    QList<Note *> notes;
    for (Note *note : this->constList()) {
        if (note->isSingleton())
            notes.append(note);
    }

    if (m_singletonNotes == notes)
        return;

    m_singletonNotes = notes;
    emit singletonNotesChanged();
}

Note *Notes::findFirstFormNote(const QString &id) const
{
    const QList<Note *> &list = this->list();
    for (Note *note : list) {
        if (note->type() == Note::FormNoteType) {
            if (id.isEmpty() || note->form()->id() == id)
                return note;
        }
    }

    return nullptr;
}

QList<Note *> Notes::findAllFormNotes(const QString &id) const
{
    QList<Note *> ret;
    const QList<Note *> &list = this->list();
    for (Note *note : list) {
        if (note->type() == Note::FormNoteType) {
            if (id.isEmpty() || note->form()->id() == id) {
                ret.append(note);
            }
        }
    }

    return ret;
}

void Notes::clearNotes()
{
    while (this->size())
        this->removeNote(this->first());
}

void Notes::serializeToJson(QJsonObject &json) const
{
    json.insert(QStringLiteral("id"), this->id());

    if (!m_kvStore->isEmpty())
        json.insert(QStringLiteral("kvStore"), m_kvStore->toJson());

    if (this->isEmpty())
        return;

    QJsonArray jsNotes;

    const QList<Note *> &notes = this->list();
    for (Note *note : notes) {
        QJsonObject jsNote = QObjectSerializer::toJson(note);
        jsNotes.append(jsNote);
    }

    json.insert(QStringLiteral("#data"), jsNotes);
}

void Notes::deserializeFromJson(const QJsonObject &json)
{
    this->setId(json.value(QStringLiteral("id")).toString());

    const QJsonArray jsKVStore = json.value(QStringLiteral("kvStore")).toArray();
    if (!jsKVStore.isEmpty())
        m_kvStore->fromJson(jsKVStore);

    const QJsonArray jsNotes = json.value(QStringLiteral("#data")).toArray();
    if (jsNotes.isEmpty())
        return;

    // Remove duplicate notes.
    const QString idAttr = QStringLiteral("id");

    QList<Note *> notes;
    QList<QJsonObject> uniqueJsNotes;
    for (const QJsonValue &jsNoteItemValue : jsNotes) {
        const QJsonObject jsNoteItem = jsNoteItemValue.toObject();
        const QString jsNoteId = jsNoteItem.value(idAttr).toString();
        bool jsNoteIsUnique = true;
        for (const QJsonObject &uniqueJsNote : std::as_const(uniqueJsNotes)) {
            if (uniqueJsNote.value(idAttr).toString() == jsNoteId) {
                jsNoteIsUnique = false;
                break;
            }
        }

        if (jsNoteIsUnique)
            uniqueJsNotes.append(jsNoteItem);
    }

    notes.reserve(jsNotes.size());
    for (const QJsonObject &jsNote : std::as_const(uniqueJsNotes)) {
        Note *note = new Note(this);
        if (QObjectSerializer::fromJson(jsNote, note))
            notes.append(note);
        else
            delete note;
    }

    this->setNotes(notes);
}

void Notes::loadOldNotes(const QJsonArray &jsNotes)
{
    if (jsNotes.isEmpty() || !this->isEmpty())
        return;

    QList<Note *> notes;
    notes.reserve(jsNotes.size());
    for (const QJsonValue &jsNotesItem : jsNotes) {
        const QJsonObject jsNote = jsNotesItem.toObject();
        Note *note = new Note(this);
        note->setType(Note::TextNoteType);
        note->setColor(QColor(jsNote.value(QStringLiteral("color")).toString()));
        note->setTitle(jsNote.value(QStringLiteral("heading")).toString());
        note->setContent(jsNote.value(QStringLiteral("content")));
        notes.append(note);
    }

    this->setNotes(notes);
}

void Notes::write(QTextCursor &cursor, const WriteOptions &options) const
{
    // Every note starts on a new page, except the first note written into the document. This is
    // tracked per document, because notes of different owners are written by different Notes.
    for (Note *note : this->constList()) {
        if ((options.includeTextNotes && note->type() == Note::TextNoteType)
            || (options.includeFormNotes && note->type() == Note::FormNoteType)
            || (options.includeCheckListNotes && note->type() == Note::CheckListNoteType)) {
            Note::WriteOptions noteOptions;
            noteOptions.includePath = options.includePath;
            noteOptions.startOnNewPage = options.notesOnNewPage
                    && cursor.document()->property("#notesWritten").toInt() > 0;
            note->write(cursor, noteOptions);
        }
    }
}

void Notes::renameCharacter(const QString &from, const QString &to)
{
    for (Note *note : this->constList())
        note->renameCharacter(from, to);

    m_kvStore->renameCharacter(from, to);
}

///////////////////////////////////////////////////////////////////////////////

NoteListModel *NoteListModel::instance()
{
    static NoteListModel *theInstance = new NoteListModel(qApp);
    return theInstance;
}

NoteListModel::NoteListModel(QObject *parent) : QAbstractListModel(parent) { }

NoteListModel::~NoteListModel() { }

Note *NoteListModel::noteAt(int row) const
{
    return row < 0 || row >= m_notes.size() ? nullptr : m_notes.at(row);
}

int NoteListModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_notes.size();
}

QVariant NoteListModel::data(const QModelIndex &index, int role) const
{
    if (index.isValid() && index.row() >= 0 && index.row() < m_notes.size() && role == NoteRole) {
        return QVariant::fromValue<QObject *>(m_notes.at(index.row()));
    }

    return QVariant();
}

QHash<int, QByteArray> NoteListModel::roleNames() const
{
    return { { NoteRole, QByteArrayLiteral("note") } };
}

static int noteSortRank(const Note *note)
{
    const Notes *notes = note->notes();
    if (notes == nullptr)
        return 100;

    switch (notes->ownerType()) {
    case Notes::StructureOwner:
        return 0;
    case Notes::CharacterOwner:
        return 1;
    case Notes::LocationOwner:
        return 2;
    case Notes::PropOwner:
        return 3;
    case Notes::RelationshipOwner:
        return 4;
    case Notes::OtherOwner:
        return 5;
    case Notes::BreakOwner: {
        const ScreenplayElement *element = notes->breakElement();
        return (element != nullptr && element->breakType() == Screenplay::Episode) ? 6 : 7;
    }
    case Notes::SceneOwner:
        return 8;
    }

    return 100;
}

static int sceneNoteScreenplayIndex(const Note *note)
{
    const Scene *scene = note->notes()->scene();
    const QList<int> idxList = scene->screenplayElementIndexList();
    return idxList.isEmpty() ? std::numeric_limits<int>::max() : idxList.first();
}

// Story, Character, Location, Prop, Relationship, Other, Episode, Act, Scene
// Scene notes are ordered by the position of their scene in the screenplay.
static bool noteLessThan(const Note *a, const Note *b)
{
    const int rankA = noteSortRank(a);
    const int rankB = noteSortRank(b);
    if (rankA != rankB)
        return rankA < rankB;

    if (rankA == 8)
        return sceneNoteScreenplayIndex(a) < sceneNoteScreenplayIndex(b);

    return false;
}

void NoteListModel::sort()
{
    if (m_notes.size() < 2)
        return;

    this->beginResetModel();
    std::stable_sort(m_notes.begin(), m_notes.end(), noteLessThan);
    this->endResetModel();
}

void NoteListModel::addNote(Note *note)
{
    // m_notes is always sorted, so a binary search gives the insertion row.
    // upper_bound keeps insertion order among equal notes.
    const auto it = std::upper_bound(m_notes.begin(), m_notes.end(), note, noteLessThan);
    const int row = int(std::distance(m_notes.begin(), it));

    this->beginInsertRows(QModelIndex(), row, row);
    m_notes.insert(row, note);
    this->endInsertRows();

    emit countChanged();
}

void NoteListModel::removeNote(Note *note)
{
    int row = m_notes.indexOf(note);
    if (row < 0)
        return;

    this->beginRemoveRows(QModelIndex(), row, row);
    m_notes.removeAt(row);
    this->endRemoveRows();

    emit countChanged();
}
