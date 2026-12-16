module Frogs exposing (main)

{-| The Frogs game, from kyclark-elm-land's Pages/Frogs.elm, as a
standalone app. templates/frogs.html has the page's heading and rules
and mounts this on #frogs-app. Build with build.sh.
-}

import Browser
import Html exposing (Html)
import Html.Attributes exposing (alt, attribute, class, for, id, selected, src, style, value)
import Html.Events exposing (onClick, onInput)
import List.Extra


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , update = update
        , subscriptions = subscriptions
        , view = view
        }


type Slot
    = LeftFrog
    | RightFrog
    | Space


type alias SlotNum =
    Int


type Msg
    = Reset
    | SlotClick SlotNum
    | Undo
    | ChangeNumberOfFrogs String


type alias Model =
    { slots : List Slot
    , goal : List Slot
    , message : List (Html Msg)
    , previousStates : List (List Slot)
    , numberOfMoves : Int
    , numberOfFrogs : Int
    }


-- INIT


initialModel : Int -> Model
initialModel numberOfFrogs =
    let
        slots =
            List.repeat numberOfFrogs LeftFrog
                ++ [ Space ]
                ++ List.repeat numberOfFrogs RightFrog
    in
    { slots = slots
    , goal = List.reverse slots
    , message = []
    , previousStates = []
    , numberOfMoves = 0
    , numberOfFrogs = numberOfFrogs
    }


init : () -> ( Model, Cmd Msg )
init () =
    ( initialModel 3
    , Cmd.none
    )


rangeOfFrogs : List Int
rangeOfFrogs =
    List.range 3 6



-- UPDATE


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        ChangeNumberOfFrogs n ->
            case String.toInt n of
                Just newNumber ->
                    let
                        min =
                            Maybe.withDefault 0 <| List.head rangeOfFrogs

                        max =
                            Maybe.withDefault 0 <|
                                List.head (List.reverse rangeOfFrogs)
                    in
                    if newNumber >= min && newNumber <= max then
                        ( initialModel newNumber, Cmd.none )

                    else
                        ( { model | message = [ Html.text "Not a valid number of frogs." ] }
                        , Cmd.none
                        )

                Nothing ->
                    ( { model
                        | message = [ Html.text <| "Cannot convert " ++ n ++ " an integer" ]
                      }
                    , Cmd.none
                    )

        Reset ->
            let
                newModel =
                    initialModel model.numberOfFrogs
            in
            ( { newModel
                | numberOfMoves = model.numberOfMoves + 1
              }
            , Cmd.none
            )

        SlotClick index ->
            let
                ( newSlots, errorMsg ) =
                    handleClick index model.slots

                newMessage =
                    case errorMsg of
                        "" ->
                            Html.text ("Move frog " ++ String.fromInt index)

                        _ ->
                            Html.text errorMsg
            in
            ( { model
                | slots = newSlots
                , message = [ newMessage ]
                , previousStates = model.slots :: model.previousStates
                , numberOfMoves = model.numberOfMoves + 1
              }
            , Cmd.none
            )

        Undo ->
            case List.length model.previousStates of
                0 ->
                    ( { model | message = [ Html.text "No previous state" ] }, Cmd.none )

                _ ->
                    ( { model
                        | slots = List.concat <| List.take 1 model.previousStates
                        , previousStates = List.drop 1 model.previousStates
                        , message = [ Html.text "Undo" ]
                        , numberOfMoves = model.numberOfMoves + 1
                      }
                    , Cmd.none
                    )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.none



-- VIEW


view : Model -> Html Msg
view model =
    let
        numberOption n =
            let
                v =
                    String.fromInt n
            in
            Html.option [ value v, selected (n == model.numberOfFrogs) ] [ Html.text v ]
    in
    Html.div []
        [ Html.div [ class "pond" ] (List.indexedMap viewSlot model.slots)
        , Html.p [ class "status", attribute "aria-live" "polite" ] model.message
        , Html.div [ class "controls", style "margin-top" "16px" ]
            [ Html.label [ for "frogs" ] [ Html.text "Number of frogs" ]
            , Html.select [ id "frogs", onInput ChangeNumberOfFrogs ]
                (List.map numberOption (List.range 3 5))
            , Html.span [] [ Html.text ("Moves: " ++ String.fromInt model.numberOfMoves) ]
            , Html.button [ class "btn", onClick Undo ] [ Html.text "Undo" ]
            , Html.button [ class "btn", onClick Reset ] [ Html.text "Reset" ]
            ]
        , Html.p [ class "won", attribute "aria-live" "polite", style "margin-top" "16px" ]
            [ Html.text (wonYet model) ]
        ]


wonYet model =
    case model.slots == model.goal of
        True ->
            "You won!"

        _ ->
            ""


viewSlot : SlotNum -> Slot -> Html Msg
viewSlot index slot =
    let
        ( imgName, altText ) =
            case slot of
                LeftFrog ->
                    ( "/img/left-frog.png", "Frog facing right" )

                RightFrog ->
                    ( "/img/right-frog.png", "Frog facing left" )

                Space ->
                    ( "/img/space.png", "Empty lily pad" )
    in
    Html.button
        [ onClick (SlotClick index)
        , attribute "aria-label" (altText ++ ", position " ++ String.fromInt index)
        ]
        [ Html.img [ src imgName, alt "" ] []
        , Html.text (String.fromInt index)
        ]


leftFrogLeap slots =
    case slots of
        x :: Space :: y :: [] ->
            [ Space, x, y ]

        x :: y :: Space :: [] ->
            [ Space, y, x ]

        x :: Space :: [] ->
            [ Space, x ]

        _ ->
            slots


rightFrogLeap slots =
    case slots of
        x :: Space :: y :: [] ->
            [ x, y, Space ]

        Space :: x :: y :: [] ->
            [ y, x, Space ]

        Space :: x :: [] ->
            [ x, Space ]

        _ ->
            slots


handleClick : SlotNum -> List Slot -> ( List Slot, String )
handleClick index slots =
    let
        thisSlot =
            List.Extra.getAt index slots
    in
    case thisSlot of
        Nothing ->
            ( slots, "Cannot move non-existing slot" )

        Just Space ->
            ( slots, "Cannot move the space" )

        _ ->
            let
                window =
                    3

                ( slotsBefore, leapSlots, slotsAfter ) =
                    case thisSlot of
                        Just LeftFrog ->
                            let
                                ( before, at ) =
                                    List.Extra.splitAt index slots
                            in
                            ( before, List.take window at, List.drop window at )

                        Just RightFrog ->
                            case index of
                                0 ->
                                    ( [], [], slots )

                                1 ->
                                    ( []
                                    , List.take 2 slots
                                    , List.drop 2 slots
                                    )

                                _ ->
                                    let
                                        twoBefore =
                                            index - (window - 1)

                                        ( x, y ) =
                                            List.Extra.splitAt twoBefore slots
                                    in
                                    ( x
                                    , List.take window y
                                    , List.drop window y
                                    )

                        _ ->
                            ( [], [], [] )

                message =
                    case List.member Space leapSlots of
                        True ->
                            ""

                        _ ->
                            "No place for the frog to move!"

                newLeapSlots =
                    case thisSlot of
                        Just LeftFrog ->
                            leftFrogLeap leapSlots

                        Just RightFrog ->
                            rightFrogLeap leapSlots

                        _ ->
                            []
            in
            ( slotsBefore ++ newLeapSlots ++ slotsAfter, message )
