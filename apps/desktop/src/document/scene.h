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

#ifndef SCENE_H
#define SCENE_H

#include <QMap>
#include <QList>
#include <QColor>
#include <QPointer>
#include <QQmlEngine>
#include <QJsonArray>
#include <QTextLayout>
#include <QUndoCommand>
#include <QReadWriteLock>
#include <QQmlListProperty>
#include <QQuickPaintedItem>
#include <QAbstractListModel>
#include <QQuickTextDocument>
#include <QImage>

#include "notes.h"
#include "modifiable.h"
#include "attachments.h"
#include "execlatertimer.h"
#include "qobjectproperty.h"
#include "qobjectserializer.h"
#include "spellcheckservice.h"
#include "genericarraymodel.h"

class Scene;
class SceneHeading;
class SceneElement;
class SceneDualDialogue;
class StructureElement;
class SceneDocumentBinder;
class SceneUndoCommand;

class SceneHeading : public QObject, public Modifiable
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("Instantiation from QML not allowed.")

public:
    explicit SceneHeading(QObject *parent = nullptr);
    ~SceneHeading() override;

    // clang-format off
    Q_PROPERTY(Scene *scene
               READ scene
               CONSTANT STORED
               false )
    // clang-format on
    Scene *scene() const { return m_scene; }

    // clang-format off
    Q_PROPERTY(bool enabled
               READ isEnabled
               WRITE setEnabled
               NOTIFY enabledChanged)
    // clang-format on
    void setEnabled(bool val);
    bool isEnabled() const { return m_enabled; }
    Q_SIGNAL void enabledChanged();

    // clang-format off
    Q_PROPERTY(QString locationType
               READ locationType
               WRITE setLocationType
               NOTIFY locationTypeChanged)
    // clang-format on
    void setLocationType(const QString &val);
    QString locationType() const { return m_locationType; }
    Q_SIGNAL void locationTypeChanged();

    // clang-format off
    Q_PROPERTY(QString location
               READ location
               WRITE setLocation
               NOTIFY locationChanged)
    // clang-format on
    void setLocation(const QString &val);
    QString location() const { return m_location; }
    Q_SIGNAL void locationChanged();

    // clang-format off
    Q_PROPERTY(QString moment
               READ moment
               WRITE setMoment
               NOTIFY momentChanged)
    // clang-format on
    void setMoment(const QString &val);
    QString moment() const { return m_moment; }
    Q_SIGNAL void momentChanged();

    // clang-format off
    Q_PROPERTY(QString editText
               READ text
               NOTIFY textChanged)
    Q_PROPERTY(QString text
               READ text
               NOTIFY textChanged)
    // clang-format on
    QString text() const { return this->toString(EditMode); }
    Q_SIGNAL void textChanged();

    // clang-format off
    Q_PROPERTY(QString displayText
               READ displayText
               NOTIFY textChanged)
    // clang-format on
    QString displayText() const { return this->toString(DisplayMode); }

    static bool parse(const QString &text, QString &locationType, QString &location,
                      QString &moment, bool strict = false);

    Q_INVOKABLE void parseFrom(const QString &text);

    // clang-format off
    Q_PROPERTY(int wordCount
               READ wordCount
               NOTIFY wordCountChanged)
    // clang-format on
    int wordCount() const { return m_wordCount; }
    Q_SIGNAL void wordCountChanged();

protected:
    void timerEvent(QTimerEvent *event) override;

private:
    friend class Scene;
    void renameCharacter(const QString &from, const QString &to);

    enum Mode { DisplayMode, EditMode };
    QString toString(Mode mode) const;
    void setWordCount(int val);
    void evaluateWordCount();
    void evaluateWordCountLater();

private:
    bool m_enabled = true;
    Scene *m_scene = nullptr;
    QString m_moment = "DAY";
    QString m_location = "Somewhere";
    QString m_locationType = "EXT";
    int m_wordCount = 0;
    QBasicTimer m_wordCountTimer;
};

class SceneElementTextVariation
{
public:
    SceneElementTextVariation() { }
    explicit SceneElementTextVariation(const QString &name, const QString &text = QString(),
                                       const QVector<QTextLayout::FormatRange> &textFormats =
                                               QVector<QTextLayout::FormatRange>())
        : m_name(name), m_text(text), m_textFormats(textFormats)
    {
    }

    void setName(const QString &val) { m_name = val; }
    QString name() const { return m_name; }

    void setText(const QString &val) { m_text = val; }
    QString text() const { return m_text; }

    void setTextFormats(const QVector<QTextLayout::FormatRange> &val) { m_textFormats = val; }
    QVector<QTextLayout::FormatRange> textFormats() const { return m_textFormats; }

    static constexpr QLatin1String defaultName { "Original" };

private:
    QString m_name = defaultName;
    QString m_text;
    QVector<QTextLayout::FormatRange> m_textFormats;
};

class SceneElement : public QObject, public Modifiable, public QObjectSerializer::Interface
{
    Q_OBJECT
    Q_INTERFACES(QObjectSerializer::Interface)
    QML_ELEMENT

public:
    Q_INVOKABLE explicit SceneElement(QObject *parent = nullptr);
    ~SceneElement() override;
    Q_SIGNAL void aboutToDelete(SceneElement *element);

    // clang-format off
    Q_PROPERTY(Scene *scene
               READ scene
               CONSTANT STORED
               false )
    // clang-format on
    Scene *scene() const { return m_scene; }

    // clang-format off
    Q_PROPERTY(SpellCheckService *spellCheck
               READ spellCheck
               CONSTANT STORED
               false )
    // clang-format on
    SpellCheckService *spellCheck() const;

    /*
     * The 'id' is a special property. It can be set only once. If it is not
     * set an ID is automatically generated whenever the property value is
     * queried for the first time.
     */
    // clang-format off
    Q_PROPERTY(QString id
               READ id
               WRITE setId
               NOTIFY idChanged)
    // clang-format on
    void setId(const QString &val);
    QString id() const;
    Q_SIGNAL void idChanged();

    enum Type {
        Action,
        Character,
        Dialogue,
        Parenthetical,
        Shot,
        Transition,
        Heading,
        Min = Action,
        Max = Heading,
        All = -1
    };
    Q_ENUM(Type)
    // clang-format off
    Q_CLASSINFO("Type.Action:icon", "qrc:/icons/screenplay/action.png")
    Q_CLASSINFO("Type.Character:icon", "qrc:/icons/screenplay/character.png")
    Q_CLASSINFO("Type.Dialogue:icon", "qrc:/icons/screenplay/dialogue.png")
    Q_CLASSINFO("Type.Parenthetical:icon", "qrc:/icons/screenplay/parenthetical.png")
    Q_CLASSINFO("Type.Shot:icon", "qrc:/icons/screenplay/shot.png")
    Q_CLASSINFO("Type.Transition:icon", "qrc:/icons/screenplay/transition.png")
    Q_CLASSINFO("Type.Heading:icon", "qrc:/icons/screenplay/heading.png")
    // clang-format on

    // clang-format off
    Q_PROPERTY(Type type
               READ type
               WRITE setType
               NOTIFY typeChanged)
    Q_CLASSINFO("UndoBundleFor_type", "cursorPosition")
    // clang-format on
    void setType(Type val);
    Type type() const { return m_type; }
    Q_SIGNAL void typeChanged();

    // clang-format off
    Q_PROPERTY(QString typeAsString
               READ typeAsString
               NOTIFY typeChanged)
    // clang-format on
    QString typeAsString() const;

    // clang-format off
    Q_PROPERTY(QString text
               READ text
               WRITE setText
               NOTIFY textChanged)
    // clang-format on
    void setText(const QString &val);
    QString text() const { return this->activeVariation().text(); }
    Q_SIGNAL void textChanged(const QString &val);

    // clang-format off
    Q_PROPERTY(QString variationName
               READ variationName
               WRITE setVariationName
               NOTIFY variationNameChanged
               STORED false)
    // clang-format on
    void setVariationName(const QString &val);
    QString variationName() const { return this->activeVariation().name(); }
    Q_SIGNAL void variationNameChanged();

    // clang-format off
    Q_PROPERTY(QStringList variationNames
               READ variationNames
               NOTIFY variationsChanged)
    // clang-format on
    QStringList variationNames() const;
    Q_SIGNAL void variationsChanged();

    // Scripts (QChar::Script) in which the text of any variation of this element is written.
    QList<int> scripts() const;

    // clang-format off
    Q_PROPERTY(int variationCount
               READ variationCount
               NOTIFY variationsChanged)
    // clang-format on
    int variationCount() const { return m_variations.size(); }

    Q_INVOKABLE bool hasVariation(const QString &name) const;
    Q_INVOKABLE bool isVariationNameAvailable(const QString &name) const;
    Q_INVOKABLE QString variationText(const QString &name) const;
    Q_INVOKABLE QString addVariation(const QString &name = QString());
    Q_INVOKABLE bool addVariationWithText(const QString &name, const QString &text);
    Q_INVOKABLE QString duplicateVariation(const QString &name = QString());
    Q_INVOKABLE void removeVariation(const QString &name);
    Q_INVOKABLE void renameVariation(const QString &from, const QString &to);
    Q_INVOKABLE void nextVariation();
    Q_INVOKABLE void previousVariation();

    // Not a Q_INVOKABLE, so that addVariation() has no overloads QML would tell apart. Keeps the
    // text formats of the source with the variation.
    bool addVariationWithFormats(const QString &name, const QString &text,
                                 const QVector<QTextLayout::FormatRange> &textFormats);

    // For use by undo commands, serialization and code that copies elements. These don't push
    // undo commands.
    QList<SceneElementTextVariation> variations() const { return m_variations; }
    int activeVariationIndex() const { return m_activeVariation; }

    int originalVariationIndex() const;
    SceneElementTextVariation originalVariation() const;
    bool isOriginalVariationHidden() const;

    void setVariations(const QList<SceneElementTextVariation> &variations, int activeIndex);

    // Same as setVariations(), but pushes an undo command. For use when pasting.
    void replaceVariations(const QList<SceneElementTextVariation> &variations, int activeIndex);

    // The JSON form of variations, as used in scene files and on the clipboard.
    static QJsonArray variationsToJson(const QList<SceneElementTextVariation> &variations);
    static QList<SceneElementTextVariation> variationsFromJson(const QJsonArray &jvariations);

    // clang-format off
    Q_PROPERTY(Qt::Alignment alignment
               READ alignment
               WRITE setAlignment
               NOTIFY alignmentChanged)
    // clang-format on
    void setAlignment(Qt::Alignment val);
    Qt::Alignment alignment() const;
    Q_SIGNAL void alignmentChanged();

    QString formattedText() const;

    bool polishText(Scene *previousScene = nullptr);
    bool capitalizeSentences();
    QList<int> autoCapitalizePositions() const;
    QList<int> autoCapitalizePositions(const QStringList &exceptions) const;
    static QList<int> autoCapitalizePositions(const QString &text,
                                              const QStringList &exceptions = {});
    static QStringList &autoCapitalizeExceptionsList();

    // clang-format off
    Q_PROPERTY(int wordCount
               READ wordCount
               NOTIFY wordCountChanged)
    // clang-format on
    int wordCount() const { return m_wordCount; }
    Q_SIGNAL void wordCountChanged();

    Q_SIGNAL void elementChanged();

    Q_INVOKABLE QJsonArray find(const QString &text, int flags) const;

    void serializeToJson(QJsonObject &) const override;
    void deserializeFromJson(const QJsonObject &obj) override;

    // For use with SceneDocumentBinder, ScreenplayTextDocument
    void setTextFormats(const QVector<QTextLayout::FormatRange> &formats);
    QVector<QTextLayout::FormatRange> textFormats() const
    {
        return this->activeVariation().textFormats();
    }
    void reportAllChanges();
    void dropAllChanges();

    bool startsDualDialogue() const;

    static QJsonArray textFormatsToJson(const QVector<QTextLayout::FormatRange> &formats);
    static QVector<QTextLayout::FormatRange> textFormatsFromJson(const QJsonArray &array);

protected:
    bool event(QEvent *event) override;
    void timerEvent(QTimerEvent *event) override;

private:
    friend class Scene;
    void renameCharacter(const QString &from, const QString &to);
    void reportSceneElementChanged(int type);

    const SceneElementTextVariation &activeVariation() const
    {
        return m_variations.at(m_activeVariation);
    }
    int indexOfVariation(const QString &name) const;
    QString nextVariationName() const;
    QString createVariation(const QString &name, bool copyActive);
    void setActiveVariation(int index);
    void reportActiveVariationChange();

    void setWordCount(int val);
    void evaluateWordCount();
    void evaluateWordCountLater();

private:
    mutable QString m_id;
    Type m_type = Action;
    Qt::Alignment m_alignment;
    Scene *m_scene = nullptr;
    int m_wordCount = 0;
    int m_activeVariation = 0;
    QList<SceneElementTextVariation> m_variations { SceneElementTextVariation() };
    mutable SpellCheckService *m_spellCheck = nullptr;
    QBasicTimer m_changeTimer;
    QBasicTimer m_wordCountTimer;
    QMap<int, int> m_changeCounters;
};

class SceneDualDialogue : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("Instantiation from QML not allowed.")

public:
    Q_INVOKABLE explicit SceneDualDialogue(QObject *parent = nullptr);
    ~SceneDualDialogue() override;
    Q_SIGNAL void aboutToDelete(SceneDualDialogue *ptr);

    enum Column { NoColumn, LeftColumn, RightColumn };
    Q_ENUM(Column)

    // clang-format off
    Q_PROPERTY(bool valid
               READ isValid
               NOTIFY validChanged)
    // clang-format on
    bool isValid() const;
    Q_SIGNAL void validChanged();

    /*
     * The 'id' is a special property. It can be set only once. If it is not
     * set an ID is automatically generated whenever the property value is
     * queried for the first time.
     */
    // clang-format off
    Q_PROPERTY(QString id
               READ id
               WRITE setId
               NOTIFY idChanged)
    // clang-format on
    void setId(const QString &val);
    QString id() const;
    Q_SIGNAL void idChanged();

    // clang-format off
    Q_PROPERTY(Scene *scene
               READ scene
               CONSTANT STORED
               false )
    // clang-format on
    Scene *scene() const { return m_scene; }

    // clang-format off
    Q_PROPERTY(SceneElement *leftCharacter
               READ leftCharacter
               NOTIFY leftCharacterChanged
               STORED false)
    // clang-format on
    SceneElement *leftCharacter() const { return m_leftCharacter; }
    Q_SIGNAL void leftCharacterChanged();

    // clang-format off
    Q_PROPERTY(SceneElement *rightCharacter
               READ rightCharacter
               NOTIFY rightCharacterChanged
               STORED false)
    // clang-format on
    SceneElement *rightCharacter() const { return m_rightCharacter; }
    Q_SIGNAL void rightCharacterChanged();

    Q_INVOKABLE QList<SceneElement *> leftElements() const;
    Q_INVOKABLE QList<SceneElement *> rightElements() const;

    Q_INVOKABLE SceneElement *firstElement() const { return m_leftCharacter; }
    Q_INVOKABLE SceneElement *lastElement() const;

    Q_INVOKABLE bool contains(SceneElement *element) const;

private:
    friend class Scene;
    void setScene(Scene *scene) { m_scene = scene; }
    void setLeftCharacter(SceneElement *element);
    void setRightCharacter(SceneElement *element);
    void onSceneAboutToRemoveElement(SceneElement *element);
    void onSceneElementChanged(SceneElement *element, int type);
    void dissolveSelf();
    void resetLeftAndRightElements();

private:
    mutable QString m_id;
    Scene *m_scene = nullptr;
    SceneElement *m_leftCharacter = nullptr;
    SceneElement *m_rightCharacter = nullptr;
    mutable QList<SceneElement *> m_leftElements, m_rightElements;
};

class DistinctElementValuesMap
{
public:
    DistinctElementValuesMap(SceneElement::Type type = SceneElement::Character);
    ~DistinctElementValuesMap();

    // These functions returns true if distinctValues() would return
    // a different list after this function returns
    bool include(SceneElement *element);
    bool remove(SceneElement *element);
    bool remove(const QString &name);
    bool isEmpty() const { return m_forwardMap.isEmpty() && m_reverseMap.isEmpty(); }

    QStringList distinctValues() const;
    bool containsValue(const QString &value) const;
    QList<SceneElement *> elements() const;
    QList<SceneElement *> elements(const QString &value) const;

    void include(const DistinctElementValuesMap &other);

private:
    SceneElement::Type m_type = SceneElement::Character;
    QMap<SceneElement *, QString> m_forwardMap;
    QMap<QString, QList<SceneElement *>> m_reverseMap;
};

class CharacterElementMap : public DistinctElementValuesMap
{
public:
    explicit CharacterElementMap() : DistinctElementValuesMap(SceneElement::Character) { }
    ~CharacterElementMap() { }

    QStringList characterNames() const { return this->distinctValues(); }
    bool containsCharacter(const QString &name) const { return this->containsValue(name); }
    QList<SceneElement *> characterElements() const { return this->elements(); }
    QList<SceneElement *> characterElements(const QString &name) const
    {
        return this->elements(name);
    }
};

class TransitionElementMap : public DistinctElementValuesMap
{
public:
    explicit TransitionElementMap() : DistinctElementValuesMap(SceneElement::Transition) { }
    ~TransitionElementMap() { }

    QStringList transitions() const { return this->distinctValues(); }
    bool containsTransition(const QString &name) const { return this->containsValue(name); }
    QList<SceneElement *> transitionElements() const { return this->elements(); }
    QList<SceneElement *> transitionElements(const QString &name) const
    {
        return this->elements(name);
    }
};

class ShotElementMap : public DistinctElementValuesMap
{
public:
    explicit ShotElementMap() : DistinctElementValuesMap(SceneElement::Shot) { }
    ~ShotElementMap() { }

    QStringList shots() const { return this->distinctValues(); }
    bool containsShot(const QString &name) const { return this->containsValue(name); }
    QList<SceneElement *> shotElements() const { return this->elements(); }
    QList<SceneElement *> shotElements(const QString &name) const { return this->elements(name); }
};

class SceneElementVariationNamesMap
{
public:
    SceneElementVariationNamesMap() { }
    ~SceneElementVariationNamesMap() { }

    // These functions return true if distinctValues() would return
    // a different list after this function returns
    bool include(SceneElement *element);
    bool remove(SceneElement *element);

    // Names are compared case-insensitively. Names are listed in the order in which they were
    // added.
    QStringList distinctValues() const;

private:
    QMap<SceneElement *, QStringList> m_forwardMap;
    QMap<QString, QList<SceneElement *>> m_reverseMap; // by lower-case name
    QMap<QString, QString> m_displayNames; // lower-case name to first spelling seen
    QList<QString> m_nameOrder; // lower-case names in the order in which they were added
};

class SceneElementScriptsMap
{
public:
    SceneElementScriptsMap() { }
    ~SceneElementScriptsMap() { }

    // These functions return true if distinctValues() would return
    // a different list after this function returns
    bool include(SceneElement *element);
    bool remove(SceneElement *element);

    // The most used scripts come first.
    QList<int> distinctValues() const;

private:
    QMap<SceneElement *, QList<int>> m_forwardMap;
    QMap<int, QList<SceneElement *>> m_reverseMap;
};

class Scene : public QAbstractListModel, public QObjectSerializer::Interface, public Modifiable
{
    Q_OBJECT
    Q_INTERFACES(QObjectSerializer::Interface)
    QML_ELEMENT

public:
    Q_INVOKABLE explicit Scene(QObject *parent = nullptr);
    ~Scene() override;
    Q_SIGNAL void aboutToDelete(Scene *scene);
    Q_SIGNAL void aboutToRemoveScene(Scene *scene);

    Scene *clone(QObject *parent) const;

    // clang-format off
    Q_PROPERTY(StructureElement *structureElement
               READ structureElement
               NOTIFY structureElementChanged
               STORED false)
    // clang-format on
    StructureElement *structureElement() const { return m_structureElement; }
    Q_SIGNAL void structureElementChanged();

    // clang-format off
    Q_PROPERTY(bool empty
               READ isEmpty
               NOTIFY sceneChanged)
    // clang-format on
    bool isEmpty() const;

    // clang-format off
    Q_PROPERTY(bool hasContent
               READ hasContent
               NOTIFY sceneChanged)
    // clang-format on
    bool hasContent() const;

    /*
     * The 'id' is a special property. It can be set only once. If it is not
     * set an ID is automatically generated whenever the property value is
     * queried for the first time.
     */
    // clang-format off
    Q_PROPERTY(QString id
               READ id
               WRITE setId
               NOTIFY idChanged)
    // clang-format on
    void setId(const QString &val);
    QString id() const;
    Q_SIGNAL void idChanged();

    // clang-format off
    Q_PROPERTY(QString name
               READ name
               NOTIFY synopsisChanged)
    // clang-format on
    QString name() const;

    // clang-format off
    Q_PROPERTY(QString title
               READ synopsis
               WRITE setSynopsis
               NOTIFY synopsisChanged
               STORED false)
    Q_PROPERTY(QString synopsis
               READ synopsis
               WRITE setSynopsis
               NOTIFY synopsisChanged)
    // clang-format on
    void setSynopsis(const QString &val);
    QString synopsis() const { return m_synopsis; }
    Q_SIGNAL void synopsisChanged();

    Q_INVOKABLE void setSynopsisDirectly(const QString &val);

    void inferSynopsisFromContent();

    // clang-format off
    Q_PROPERTY(bool hasSynopsis
               READ hasSynopsis
               NOTIFY synopsisChanged)
    // clang-format on
    bool hasSynopsis() const { return !m_synopsis.isEmpty(); }

    Q_INVOKABLE void trimSynopsis();

    // clang-format off
    Q_PROPERTY(QStringList indexCardFieldValues
               READ indexCardFieldValues
               WRITE setIndexCardFieldValues
               NOTIFY indexCardFieldValuesChanged)
    // clang-format on
    void setIndexCardFieldValues(const QStringList &val);
    QStringList indexCardFieldValues() const { return m_indexCardFieldValues; }
    Q_SIGNAL void indexCardFieldValuesChanged();

    // clang-format off
    Q_PROPERTY(QColor color
               READ color
               WRITE setColor
               NOTIFY colorChanged)
    // clang-format on
    void setColor(const QColor &val);
    QColor color() const { return m_color; }
    Q_SIGNAL void colorChanged();

    // clang-format off
    Q_PROPERTY(QColor highlightColor
               READ highlightColor
               NOTIFY colorChanged)
    // clang-format on
    QColor highlightColor() const;

    // clang-format off
    Q_PROPERTY(bool enabled
               READ isEnabled
               WRITE setEnabled
               NOTIFY enabledChanged)
    // clang-format on
    void setEnabled(bool val);
    bool isEnabled() const { return m_enabled; }
    Q_SIGNAL void enabledChanged();

    // Keep this updated and synced with SceneTypeImage.qml
    // clang-format off
    Q_CLASSINFO("Type.Standard:icon", "qrc:/icons/content/blank.png")
    Q_CLASSINFO("Type.Song:icon", "qrc:/icons/content/music.png")
    Q_CLASSINFO("Type.Action:icon", "qrc:/icons/content/fight.png")
    Q_CLASSINFO("Type.Montage:icon", "qrc:/icons/content/montage.png")
    // clang-format on

    enum Type { Standard = 0, Song, Action, Montage };
    Q_ENUM(Type)
    // clang-format off
    Q_PROPERTY(Type type
               READ type
               WRITE setType
               NOTIFY typeChanged)
    // clang-format on
    void setType(Type val);
    Type type() const { return m_type; }
    Q_SIGNAL void typeChanged();

    // clang-format off
    Q_PROPERTY(QString comments
               READ comments
               WRITE setComments
               NOTIFY commentsChanged)
    // clang-format on
    void setComments(const QString &val);
    QString comments() const { return m_comments; }
    Q_SIGNAL void commentsChanged();

    // clang-format off
    Q_PROPERTY(bool isBeingReset
               READ isBeingReset
               NOTIFY resetStateChanged)
    // clang-format on
    bool isBeingReset() const { return m_isBeingReset; }
    Q_SIGNAL void resetStateChanged();

    // clang-format off
    Q_PROPERTY(bool undoRedoEnabled
               READ isUndoRedoEnabled
               WRITE setUndoRedoEnabled
               NOTIFY undoRedoEnabledChanged
               STORED false)
    // clang-format on
    void setUndoRedoEnabled(bool val);
    bool isUndoRedoEnabled() const { return m_undoRedoEnabled; }
    Q_SIGNAL void undoRedoEnabledChanged();

    // clang-format off
    Q_PROPERTY(int cursorPosition
               READ cursorPosition
               WRITE setCursorPosition
               NOTIFY cursorPositionChanged
               STORED false)
    // clang-format on
    void setCursorPosition(int val);
    int cursorPosition() const { return m_cursorPosition; }
    Q_SIGNAL void cursorPositionChanged();

    // clang-format off
    Q_PROPERTY(SceneHeading *heading
               READ heading
               CONSTANT )
    // clang-format on
    SceneHeading *heading() const { return m_heading; }

    // clang-format off
    Q_PROPERTY(bool hasCharacters
               READ hasCharacters
               NOTIFY characterNamesChanged)
    // clang-format on
    bool hasCharacters() const { return !m_characterElementMap.isEmpty(); }

    // clang-format off
    Q_PROPERTY(QStringList characterNames
               READ characterNames
               NOTIFY characterNamesChanged)
    // clang-format on
    QStringList characterNames() const { return m_sortedCharacterNames; }
    Q_SIGNAL void characterNamesChanged();

    Q_INVOKABLE bool hasCharacter(const QString &characterName) const;
    Q_INVOKABLE int characterPresence(const QString &characterName) const;
    Q_INVOKABLE void addMuteCharacter(const QString &characterName);
    Q_INVOKABLE void removeMuteCharacter(const QString &characterName);
    Q_INVOKABLE bool isCharacterMute(const QString &characterName) const;
    Q_INVOKABLE bool isCharacterVisible(const QString &characterName) const;
    void scanMuteCharacters(const QStringList &characterNames = QStringList());

    // clang-format off
    Q_PROPERTY(QString act
               READ act
               NOTIFY actChanged
               STORED false)
    // clang-format on
    void setAct(const QString &val);
    QString act() const { return m_act; }
    Q_SIGNAL void actChanged();

    // clang-format off
    Q_PROPERTY(int actIndex
               READ actIndex
               NOTIFY actIndexChanged
               STORED false)
    // clang-format on
    void setActIndex(const int &val);
    int actIndex() const { return m_actIndex; }
    Q_SIGNAL void actIndexChanged();

    // clang-format off
    Q_PROPERTY(int episodeIndex
               READ episodeIndex
               NOTIFY episodeIndexChanged)
    // clang-format on
    void setEpisodeIndex(const int &val);
    int episodeIndex() const { return m_episodeIndex; }
    Q_SIGNAL void episodeIndexChanged();

    // clang-format off
    Q_PROPERTY(QString episode
               READ episode
               NOTIFY episodeChanged)
    // clang-format on
    void setEpisode(const QString &val);
    QString episode() const { return m_episode; }
    Q_SIGNAL void episodeChanged();

    // clang-format off
    Q_PROPERTY(QList<int> screenplayElementIndexList
               READ screenplayElementIndexList
               NOTIFY screenplayElementIndexListChanged
               STORED false)
    // clang-format on
    void setScreenplayElementIndexList(const QList<int> &val);
    QList<int> screenplayElementIndexList() const { return m_screenplayElementIndexList; }
    Q_SIGNAL void screenplayElementIndexListChanged();

    // clang-format off
    Q_PROPERTY(bool addedToScreenplay
               READ isAddedToScreenplay
               NOTIFY addedToScreenplayChanged)
    // clang-format on
    bool isAddedToScreenplay() const { return !m_screenplayElementIndexList.isEmpty(); }
    Q_SIGNAL void addedToScreenplayChanged();

    // clang-format off
    Q_PROPERTY(QStringList groups
               READ groups
               WRITE setGroups
               NOTIFY groupsChanged)
    // clang-format on
    void setGroups(const QStringList &val);
    QStringList groups() const { return m_groups; }
    Q_SIGNAL void groupsChanged();

    Q_INVOKABLE void addToGroup(const QString &group);
    Q_INVOKABLE void removeFromGroup(const QString &group);
    Q_INVOKABLE bool isInGroup(const QString &group) const;
    void verifyGroups(const QJsonArray &groupsModel);

    // clang-format off
    Q_PROPERTY(QStringList tags
               READ tags
               WRITE setTags
               NOTIFY tagsChanged)
    // clang-format on
    void setTags(const QStringList &val);
    QStringList tags() const { return m_tags; }
    Q_SIGNAL void tagsChanged();

    Q_INVOKABLE void addTag(const QString &tag);
    Q_INVOKABLE void removeTag(const QString &tag);
    Q_INVOKABLE bool hasTag(const QString &tag) const;

    // clang-format off
    Q_PROPERTY(int wordCount
               READ wordCount
               NOTIFY wordCountChanged)
    // clang-format on
    int wordCount() const { return m_wordCount; }
    Q_SIGNAL void wordCountChanged();

    // clang-format off
    Q_PROPERTY(QQmlListProperty<SceneElement> elements
               READ elements
               NOTIFY elementCountChanged)
    // clang-format on
    QQmlListProperty<SceneElement> elements();
    Q_INVOKABLE SceneElement *appendElement(const QString &text, int type = SceneElement::Action);
    Q_INVOKABLE void addElement(SceneElement *ptr);
    Q_INVOKABLE void insertElementAfter(SceneElement *ptr, SceneElement *after);
    Q_INVOKABLE void insertElementBefore(SceneElement *ptr, SceneElement *before);
    Q_INVOKABLE void insertElementAt(SceneElement *ptr, int index);
    Q_INVOKABLE void removeElement(SceneElement *ptr);
    Q_INVOKABLE int indexOfElement(SceneElement *ptr) { return m_elements.indexOf(ptr); }
    Q_INVOKABLE SceneElement *elementAt(int index) const;
    Q_INVOKABLE SceneElement *findElementById(const QString &id) const;
    void setElements(const QList<SceneElement *> &list);
    // clang-format off
    Q_PROPERTY(int elementCount
               READ elementCount
               NOTIFY elementCountChanged)
    // clang-format on
    int elementCount() const;
    Q_INVOKABLE void clearElements();
    Q_SIGNAL void elementCountChanged();

    Q_INVOKABLE void removeLastElementIfEmpty();

    // clang-format off
    Q_PROPERTY(QList<SceneDualDialogue *> dualDialogues
               READ dualDialogues
               NOTIFY dualDialoguesChanged
               STORED false)
    // clang-format on
    QList<SceneDualDialogue *> dualDialogues() const { return m_dualDialogues; }
    Q_SIGNAL void dualDialoguesChanged();

    // clang-format off
    Q_PROPERTY(bool hasDualDialogues
               READ hasDualDialogues
               NOTIFY dualDialoguesChanged)
    // clang-format on
    bool hasDualDialogues() const { return !m_dualDialogues.isEmpty(); }
    Q_SIGNAL void hasDualDialoguesChanged();

    struct DualDialogueToggleResult
    {
        enum Status { Unknown, Created, Dissolved, Failed };
        Status status = Unknown;
        SceneDualDialogue *group = nullptr;
        QString reason;
    };

    SceneDualDialogue *createDualDialogue(SceneElement *element);
    bool dissolveDualDialogue(SceneElement *element);
    DualDialogueToggleResult toggleDualDialogue(SceneElement *element);

    bool canCreateDualDialogue(SceneElement *element, QString *reason = nullptr) const;
    bool canDissolveDualDialogue(SceneElement *element, QString *reason = nullptr) const;
    bool canToggleDualDialogue(SceneElement *element, QString *reason = nullptr) const;

    SceneDualDialogue *findContainingDualDialogue(SceneElement *element) const;
    QList<SceneElement *> findCharacterDialogueRun(SceneElement *element) const;

    enum SceneElementChangeType { ElementTypeChange, ElementTextChange };

signals:
    void sceneElementChanged(SceneElement *element, Scene::SceneElementChangeType type);
    void aboutToRemoveSceneElement(SceneElement *element);
    void sceneChanged();
    void sceneRefreshed();
    void sceneAboutToReset();
    void sceneReset(int cursorPosition, SceneElement *inElement = nullptr);
    void sceneElementVariationChanged(SceneElement *element);

public:
    // clang-format off
    Q_PROPERTY(Notes *notes
               READ notes
               CONSTANT )
    // clang-format on
    Notes *notes() const { return m_notes; }

    Q_INVOKABLE void beginUndoCapture(bool allowMerging = true);
    Q_INVOKABLE void endUndoCapture();

    // clang-format off
    Q_PROPERTY(bool inUndoCapture
               READ inUndoCapture
               NOTIFY inUndoCaptureChanged)
    // clang-format on
    bool inUndoCapture() const { return m_pushUndoCommand != nullptr; }
    Q_SIGNAL void inUndoCaptureChanged();

    Q_INVOKABLE bool polishText(Scene *previousScene = nullptr);
    Q_INVOKABLE bool capitalizeSentences();

    // clang-format off
    Q_PROPERTY(QString excerpt
               READ excerpt
               NOTIFY excerptChanged)
    // clang-format on
    QString excerpt() const { return m_excerpt; }
    Q_SIGNAL void excerptChanged();

    // clang-format off
    Q_PROPERTY(QString summary
               READ summary
               NOTIFY summaryChanged)
    // clang-format on
    QString summary() const { return this->hasSynopsis() ? m_synopsis : m_excerpt; }
    Q_SIGNAL void summaryChanged();

    // Used by stats report generator code.
    QHash<QString, QList<SceneElement *>> dialogueElements() const;

    Scene *splitScene(SceneElement *element, int textPosition, QObject *parent = nullptr);
    bool mergeInto(Scene *another);

    // QAbstractItemModel interface
    enum Roles { SceneElementRole = Qt::UserRole };
    int rowCount(const QModelIndex &parent) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    // Serializing functions for use with Undo/Redo
    QByteArray toByteArray() const;
    bool resetFromByteArray(const QByteArray &bytes);
    static Scene *fromByteArray(const QByteArray &bytes);

    // clang-format off
    Q_PROPERTY(QJsonObject characterRelationshipGraph
               READ characterRelationshipGraph
               WRITE setCharacterRelationshipGraph
               NOTIFY characterRelationshipGraphChanged)
    // clang-format on
    void setCharacterRelationshipGraph(const QJsonObject &val);
    QJsonObject characterRelationshipGraph() const { return m_characterRelationshipGraph; }
    Q_SIGNAL void characterRelationshipGraphChanged();

    // clang-format off
    Q_PROPERTY(Attachments *attachments
               READ attachments
               CONSTANT )
    // clang-format on
    Attachments *attachments() const { return m_attachments; }

    // QObjectSerializer::Interface interface
    void serializeToJson(QJsonObject &json) const override;
    void deserializeFromJson(const QJsonObject &json) override;
    bool canSetPropertyFromObjectList(const QString &propName) const override;
    void setPropertyFromObjectList(const QString &propName,
                                   const QList<QObject *> &objects) override;

    // Text Document Export Support
    struct WriteOptions
    {
        WriteOptions() { }
        int headingLevel = 3;
        bool includeFeaturedPhoto = true;
        bool includeSynopsis = true;
        bool includeIndexCardFields = true;
        bool includeComments = true;
        bool includeContent = false;
        bool includeTextNotes = true;
        bool includeFormNotes = true;
        bool includeHeading = true;
        bool includePath = false;
        bool notesOnNewPage = false;
    };
    void write(QTextCursor &cursor, const WriteOptions &options = WriteOptions()) const;

protected:
    bool event(QEvent *event) override;
    void timerEvent(QTimerEvent *event) override;

private:
    void setStructureElement(StructureElement *ptr);
    QList<SceneElement *> elementsList() const { return m_elements; }
    void setElementsList(const QList<SceneElement *> &list);
    void onSceneElementChanged(SceneElement *element, SceneElementChangeType type);
    void onAboutToRemoveSceneElement(SceneElement *element);
    void onAboutToRemoveDualDialogue(SceneDualDialogue *group);
    const CharacterElementMap &characterElementMap() const { return m_characterElementMap; }
    void renameCharacter(const QString &from, const QString &to);
    void evaluateSortedCharacterNames();
    void setWordCount(int val);
    void evaluateWordCount();
    void evaluateWordCountLater();
    void trimIndexCardFieldValues();

    void evaluateExcerpt();
    void setExcerpt(const QString &val);

private:
    friend class Structure;
    friend class StructureElement;
    friend class SceneElement;
    friend class SceneHeading;
    friend class SceneDocumentBinder;
    friend class SceneDualDialogue;

    int m_actIndex = -1;
    int m_cursorPosition = -1;
    int m_episodeIndex = -1;
    int m_wordCount = 0;

    Type m_type = Standard;

    bool m_enabled = true;
    bool m_inSetElementsList = false;
    bool m_isBeingReset = false;
    bool m_undoRedoEnabled = false;

    QString m_act;
    QString m_comments;
    QString m_episode;
    QString m_excerpt;
    QString m_synopsis;
    mutable QString m_id;

    QStringList m_groups;
    QStringList m_indexCardFieldValues;
    QStringList m_sortedCharacterNames;
    QStringList m_tags;

    QColor m_color = QColor(Qt::white);
    QBasicTimer m_wordCountTimer;
    QJsonObject m_characterRelationshipGraph;
    QList<int> m_screenplayElementIndexList;

    CharacterElementMap m_characterElementMap;

    Notes *m_notes = nullptr;
    Attachments *m_attachments = nullptr;
    SceneHeading *m_heading = nullptr;
    SceneUndoCommand *m_pushUndoCommand = nullptr;
    StructureElement *m_structureElement = nullptr;

    static void staticAppendElement(QQmlListProperty<SceneElement> *list, SceneElement *ptr);
    static void staticClearElements(QQmlListProperty<SceneElement> *list);
    static SceneElement *staticElementAt(QQmlListProperty<SceneElement> *list, qsizetype index);
    static qsizetype staticElementCount(QQmlListProperty<SceneElement> *list);
    QList<SceneElement *> m_elements;

    QList<SceneDualDialogue *> m_dualDialogues;
};

class ScreenplayFormat;
class SceneSizeHintItem : public QQuickItem
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit SceneSizeHintItem(QQuickItem *parent = nullptr);
    ~SceneSizeHintItem() override;

    // clang-format off
    Q_PROPERTY(Scene *scene
               READ scene
               WRITE setScene
               NOTIFY sceneChanged
               RESET sceneReset)
    // clang-format on
    void setScene(Scene *val);
    Scene *scene() const { return m_scene; }
    Q_SIGNAL void sceneChanged();

    // clang-format off
    Q_PROPERTY(bool trackSceneChanges
               READ trackSceneChanges
               WRITE setTrackSceneChanges
               NOTIFY trackSceneChangesChanged)
    // clang-format on
    void setTrackSceneChanges(bool val);
    bool trackSceneChanges() const { return m_trackSceneChanges; }
    Q_SIGNAL void trackSceneChangesChanged();

    // clang-format off
    Q_MOC_INCLUDE("screenplayformat.h")
    Q_PROPERTY(ScreenplayFormat *format
               READ format
               WRITE setFormat
               NOTIFY formatChanged)
    // clang-format on
    void setFormat(ScreenplayFormat *val);
    ScreenplayFormat *format() const { return m_format; }
    Q_SIGNAL void formatChanged();

    // clang-format off
    Q_PROPERTY(bool trackFormatChanges
               READ trackFormatChanges
               WRITE setTrackFormatChanges
               NOTIFY trackFormatChangesChanged)
    // clang-format on
    void setTrackFormatChanges(bool val);
    bool trackFormatChanges() const { return m_trackFormatChanges; }
    Q_SIGNAL void trackFormatChangesChanged();

    // clang-format off
    Q_PROPERTY(qreal contentWidth
               READ contentWidth
               NOTIFY contentWidthChanged)
    // clang-format on
    qreal contentWidth() const { return m_contentWidth; }
    Q_SIGNAL void contentWidthChanged();

    // clang-format off
    Q_PROPERTY(qreal contentHeight
               READ contentHeight
               NOTIFY contentHeightChanged)
    // clang-format on
    qreal contentHeight() const { return m_contentHeight; }
    Q_SIGNAL void contentHeightChanged();

    // clang-format off
    Q_PROPERTY(bool asynchronous
               READ isAsynchronous
               WRITE setAsynchronous
               NOTIFY asynchronousChanged)
    // clang-format on
    void setAsynchronous(bool val);
    bool isAsynchronous() const { return m_asynchronous; }
    Q_SIGNAL void asynchronousChanged();

    // clang-format off
    Q_PROPERTY(bool active
               READ isActive
               WRITE setActive
               NOTIFY activeChanged)
    // clang-format on
    void setActive(bool val);
    bool isActive() const { return m_active; }
    Q_SIGNAL void activeChanged();

    // clang-format off
    Q_PROPERTY(bool hasPendingComputeSize
               READ hasPendingComputeSize
               NOTIFY hasPendingComputeSizeChanged)
    // clang-format on
    bool hasPendingComputeSize() const { return m_hasPendingComputeSize; }
    Q_SIGNAL void hasPendingComputeSizeChanged();

    // QQmlParserStatus interface
    void classBegin() override;
    void componentComplete() override;

protected:
    void timerEvent(QTimerEvent *te) override;
    QSGNode *updatePaintNode(QSGNode *oldNode, UpdatePaintNodeData *) override;

private:
    void updateSize(const QSizeF &size);
    void updateSizeAndImageLater();
    void updateSizeAndImageNow();
    void sceneReset();
    void onSceneChanged();
    void formatReset();
    void onFormatChanged();

    void setContentWidth(qreal val);
    void setContentHeight(qreal val);
    void setHasPendingComputeSize(bool val);

private:
    bool m_active = true;
    bool m_asynchronous = true;
    qreal m_contentWidth = 0;
    qreal m_contentHeight = 0;
    QImage m_documentImage;
    bool m_componentComplete = false;
    bool m_trackSceneChanges = true;
    bool m_trackFormatChanges = true;
    ExecLaterTimer m_updateTimer;
    bool m_hasPendingComputeSize = false;
    QObjectProperty<Scene> m_scene;
    QObjectProperty<ScreenplayFormat> m_format;
};

// Used only for querying and applying tagging to a bunch of scenes
class ScreenplayPaginator;
class SceneGroup : public GenericArrayModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit SceneGroup(QObject *parent = nullptr);
    ~SceneGroup() override;

    Q_INVOKABLE void toggle(int row);
    Q_SIGNAL void toggled(int row);

    // clang-format off
    Q_PROPERTY(QStringList groupActs
               READ groupActs
               NOTIFY groupActsChanged)
    // clang-format on
    QStringList groupActs() const { return m_groupActs; }
    Q_SIGNAL void groupActsChanged();

    // clang-format off
    Q_PROPERTY(bool hasGroupActs
               READ hasGroupActs
               NOTIFY groupActsChanged)
    // clang-format on
    bool hasGroupActs() const { return !m_groupActs.isEmpty(); }

    // clang-format off
    Q_PROPERTY(QStringList sceneStackIds
               READ sceneStackIds
               NOTIFY sceneStackIdsChanged)
    // clang-format on
    QStringList sceneStackIds() const { return m_sceneStackIds; }
    Q_SIGNAL void sceneStackIdsChanged();

    // clang-format off
    Q_PROPERTY(bool hasSceneStackIds
               READ hasSceneStackIds
               NOTIFY sceneStackIdsChanged)
    // clang-format on
    bool hasSceneStackIds() const { return !m_sceneStackIds.isEmpty(); }

    // clang-format off
    Q_PROPERTY(bool canBeStacked
               READ canBeStacked
               NOTIFY canBeStackedChanged)
    // clang-format on
    bool canBeStacked() const { return m_canBeStacked; }
    Q_SIGNAL void canBeStackedChanged();

    // clang-format off
    Q_PROPERTY(bool canBeUnstacked
               READ canBeUnstacked
               NOTIFY sceneStackIdsChanged)
    // clang-format on
    bool canBeUnstacked() const { return m_sceneStackIds.size() == 1; }

    Q_INVOKABLE bool stack();
    Q_INVOKABLE bool unstack();

    // clang-format off
    Q_PROPERTY(QStringList sceneActs
               READ sceneActs
               NOTIFY sceneActsChanged)
    // clang-format on
    QStringList sceneActs() const { return m_sceneActs; }
    Q_SIGNAL void sceneActsChanged();

    // clang-format off
    Q_PROPERTY(bool hasSceneActs
               READ hasSceneActs
               NOTIFY sceneActsChanged)
    // clang-format on
    bool hasSceneActs() const { return !m_sceneActs.isEmpty(); }

    // clang-format off
    Q_PROPERTY(QStringList openTags
               READ openTags
               NOTIFY openTagsChanged)
    // clang-format on
    QStringList openTags() const { return m_openTags; }
    Q_SIGNAL void openTagsChanged();

    // clang-format off
    Q_PROPERTY(bool hasOpenTags
               READ hasOpenTags
               NOTIFY openTagsChanged)
    // clang-format on
    bool hasOpenTags() const { return !m_openTags.isEmpty(); }

    Q_INVOKABLE bool addOpenTag(const QString &tag);
    Q_INVOKABLE bool removeOpenTag(const QString &tag);
    Q_INVOKABLE bool hasOpenTag(const QString &tag) const;

    // Custom properties
    // clang-format off
    Q_MOC_INCLUDE("structure.h")
    Q_PROPERTY(Structure *structure
               READ structure
               WRITE setStructure
               NOTIFY structureChanged)
    // clang-format on
    void setStructure(Structure *val);
    Structure *structure() const { return m_structure; }
    Q_SIGNAL void structureChanged();

    // clang-format off
    Q_PROPERTY(QQmlListProperty<Scene> scenes
               READ scenes
               NOTIFY sceneCountChanged)
    // clang-format on
    QQmlListProperty<Scene> scenes();
    Q_INVOKABLE void addScene(Scene *ptr);
    Q_INVOKABLE void removeScene(Scene *ptr);
    Q_INVOKABLE Scene *sceneAt(int index) const;

    // clang-format off
    Q_PROPERTY(int sceneCount
               READ sceneCount
               NOTIFY sceneCountChanged)
    // clang-format on
    int sceneCount() const { return m_scenes.size(); }
    Q_INVOKABLE void clearScenes();
    Q_SIGNAL void sceneCountChanged();

    /**
     * NOTE: Scene Lengths are evaluated only if the number
     * of scenes in the group are two or more.
     */

    // clang-format off
    Q_PROPERTY(bool evaluateLengths
               READ isEvaluateLengths
               WRITE setEvaluateLengths
               NOTIFY evaluateLengthsChanged)
    // clang-format on
    void setEvaluateLengths(bool val);
    bool isEvaluateLengths() const { return m_evaluateLengths; }
    Q_SIGNAL void evaluateLengthsChanged();

    // clang-format off
    Q_PROPERTY(bool evaluatingLengths
               READ isEvaluatingLengths
               NOTIFY evaluatingLengthsChanged)
    // clang-format on
    bool isEvaluatingLengths() const;
    Q_SIGNAL void evaluatingLengthsChanged();

    // clang-format off
    Q_PROPERTY(int pageCount
               READ pageCount
               NOTIFY lengthsUpdated)
    // clang-format on
    int pageCount() const;

    // clang-format off
    Q_PROPERTY(QTime timeLength
               READ timeLength
               NOTIFY lengthsUpdated)
    // clang-format on
    QTime timeLength() const;

    // clang-format off
    Q_PROPERTY(qreal pixelLength
               READ pixelLength
               NOTIFY lengthsUpdated)
    // clang-format on
    int pixelLength() const;

    // clang-format off
    Q_PROPERTY(QString pageLength1_8
               READ pageLength1_8
               NOTIFY lengthsUpdated)
    // clang-format on
    QString pageLength1_8() const;

    Q_INVOKABLE SceneGroup *clone(QObject *parent = nullptr) const;

signals:
    void lengthsUpdated();

protected:
    void timerEvent(QTimerEvent *te) override;

private:
    void setOpenTags(const QStringList &val);
    void setSceneActs(const QStringList &val);
    void setGroupActs(const QStringList &val);
    void setSceneStackIds(const QStringList &val);
    void setCanBeStacked(bool val);
    void reload();
    void reeval();
    void reevalLater();
    void evaluateLengths();

private:
    static void staticAppendScene(QQmlListProperty<Scene> *list, Scene *ptr);
    static void staticClearScenes(QQmlListProperty<Scene> *list);
    static Scene *staticSceneAt(QQmlListProperty<Scene> *list, qsizetype index);
    static qsizetype staticSceneCount(QQmlListProperty<Scene> *list);

    bool m_canBeStacked = false;
    bool m_evaluateLengths = false;

    QStringList m_openTags;
    QStringList m_sceneActs;
    QStringList m_groupActs;
    QStringList m_sceneStackIds;

    QList<Scene *> m_scenes;

    QJsonArray &m_groups;

    ExecLaterTimer m_reevalTimer;
    ScreenplayPaginator *m_paginator = nullptr;
    QObjectProperty<Structure> m_structure;
};

#endif // SCENE_H
