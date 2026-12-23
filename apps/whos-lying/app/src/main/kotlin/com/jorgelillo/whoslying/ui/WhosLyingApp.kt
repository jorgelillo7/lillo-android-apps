package com.jorgelillo.whoslying.ui

import android.widget.Toast
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavDestination
import androidx.navigation.NavDestination.Companion.hasRoute
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import androidx.navigation.toRoute
import com.jorgelillo.core.designsystem.KeepScreenOn
import com.jorgelillo.core.designsystem.LilloConfirmDialog
import com.jorgelillo.core.designsystem.rememberLeaveGuard
import com.jorgelillo.core.platform.shareText
import com.jorgelillo.whoslying.R
import com.jorgelillo.whoslying.WhosLyingApplication
import com.jorgelillo.whoslying.domain.Match
import com.jorgelillo.whoslying.domain.Rules
import com.jorgelillo.whoslying.domain.SampleRound
import com.jorgelillo.whoslying.domain.WordPack
import com.jorgelillo.whoslying.ui.screens.CountdownScreen
import com.jorgelillo.whoslying.ui.screens.DEFAULT_PACK_EMOJI
import com.jorgelillo.whoslying.ui.screens.DebateScreen
import com.jorgelillo.whoslying.ui.screens.DrawingScreen
import com.jorgelillo.whoslying.ui.screens.ExposeScreen
import com.jorgelillo.whoslying.ui.screens.HomeGroup
import com.jorgelillo.whoslying.ui.screens.HomeScreen
import com.jorgelillo.whoslying.ui.screens.HowToSheet
import com.jorgelillo.whoslying.ui.screens.ModesSheet
import com.jorgelillo.whoslying.ui.screens.PLAY_STORE_URL
import com.jorgelillo.whoslying.ui.screens.PackEditScreen
import com.jorgelillo.whoslying.ui.screens.PackPickerScreen
import com.jorgelillo.whoslying.ui.screens.PacksScreen
import com.jorgelillo.whoslying.ui.screens.PlayersScreen
import com.jorgelillo.whoslying.ui.screens.PodiumScreen
import com.jorgelillo.whoslying.ui.screens.RankingScreen
import com.jorgelillo.whoslying.ui.screens.ReportSheet
import com.jorgelillo.whoslying.ui.screens.ResultScreen
import com.jorgelillo.whoslying.ui.screens.RevealScreen
import com.jorgelillo.whoslying.ui.screens.SampleRoundScreen
import com.jorgelillo.whoslying.ui.screens.SettingsSheet
import com.jorgelillo.whoslying.ui.screens.SetupScreen
import com.jorgelillo.whoslying.ui.screens.StatsSheet
import com.jorgelillo.whoslying.ui.screens.TimeUpScreen
import com.jorgelillo.whoslying.ui.screens.VotingScreen
import com.jorgelillo.whoslying.ui.screens.WelcomeDialog
import com.jorgelillo.whoslying.ui.screens.podiumText
import kotlinx.coroutines.launch
import kotlinx.serialization.Serializable

// Destinations, as type-safe routes (Navigation Compose + kotlinx.serialization). Internal, not
// private: the serializer of a private object can't be reached by reflection on the JVM (tests).
@Serializable
internal data object Home

@Serializable
internal data object Players

@Serializable
internal data object Setup

@Serializable
internal data object Reveal

@Serializable
internal data object Countdown

@Serializable
internal data object Debate

@Serializable
internal data object TimeUp

@Serializable
internal data object Vote

@Serializable
internal data object Expose

@Serializable
internal data object Result

@Serializable
internal data object Ranking

@Serializable
internal data object Podium

/** The practice round from the home: its own game, never saved. */
@Serializable
internal data object Sample

@Serializable
internal data object PickPacks

@Serializable
internal data object Packs

/** Edit a custom pack ([id]), start a new one (both null) or a copy of a built-in one ([copyOf]). */
@Serializable
internal data class PackEdit(val id: String? = null, val copyOf: String? = null)

@Composable
internal fun WhosLyingApp(app: WhosLyingApplication, incomingText: String? = null, onConsumeIncoming: () -> Unit = {}) {
    val language = LocalConfiguration.current.locales[0].language
    // Keyed by language so the built-in packs follow a language change while the app is open.
    val vm: GameViewModel = viewModel(key = "game-$language", factory = GameViewModel.factory(app.repository, language))
    val saved by vm.saved.collectAsStateWithLifecycle()
    val currentGame by vm.game.collectAsStateWithLifecycle()
    val lastElimination by vm.lastElimination.collectAsStateWithLifecycle()
    val lastPoints by vm.lastPoints.collectAsStateWithLifecycle()
    val voteForced by vm.voteForced.collectAsStateWithLifecycle()
    val state = saved ?: return // first disk read in progress (a few ms)
    val nav = rememberNavController()
    var showHowTo by rememberSaveable { mutableStateOf(false) }
    var showAbout by rememberSaveable { mutableStateOf(false) }
    var showModes by rememberSaveable { mutableStateOf(false) }
    var showStats by rememberSaveable { mutableStateOf(false) }
    var showReport by rememberSaveable { mutableStateOf(false) }
    // The welcome note: until "don't show again", once per app start; also from Settings.
    var welcomeClosedThisTime by rememberSaveable { mutableStateOf(false) }
    var showWelcomeAgain by rememberSaveable { mutableStateOf(false) }
    val context = LocalContext.current
    val resources = LocalResources.current
    val importPack: (String) -> Unit = { text ->
        val message = when (val result = vm.importPack(text)) {
            is PackImport.Saved -> resources.getString(R.string.pack_imported, result.pack.name)

            PackImport.NotAPack -> resources.getString(R.string.pack_import_invalid)

            PackImport.Full -> resources.getQuantityString(
                R.plurals.pack_import_full,
                GameViewModel.MAX_CUSTOM_PACKS,
                GameViewModel.MAX_CUSTOM_PACKS
            )
        }
        Toast.makeText(context, message, Toast.LENGTH_LONG).show()
    }
    // A pack shared from another phone: add it and show the packs.
    val incomingHandled by rememberUpdatedState(onConsumeIncoming)
    LaunchedEffect(incomingText) {
        if (incomingText != null) {
            importPack(incomingText)
            incomingHandled()
            nav.navigate(Packs) { launchSingleTop = true }
        }
    }

    // From the first card to the last vote the phone goes round or lies on the table, untouched for minutes.
    val destination = nav.currentBackStackEntryAsState().value?.destination
    KeepScreenOn(destination?.isRound() == true)

    NavHost(nav, startDestination = Home) {
        composable<Home> {
            HomeScreen(
                group = HomeGroup(state.players, state.settings, state.scores, state.roundsPlayed),
                // Setup goes under the round, as when the match started there: every later screen
                // pops back to it, and a pop to a screen not on the stack would leave the old one up.
                onContinueMatch = {
                    if (vm.startGame()) {
                        nav.navigate(Setup)
                        nav.navigate(Reveal)
                    }
                },
                onNewMatch = {
                    vm.resetScores()
                    nav.navigate(Setup)
                },
                onPlay = {
                    // A group already set up goes straight to setup; its players are one row away.
                    if (state.players.size >= Rules.MIN_PLAYERS) nav.navigate(Setup) else nav.navigate(Players)
                },
                onHowTo = { showHowTo = true },
                onModes = { showModes = true },
                onPacks = { nav.navigate(Packs) },
                onAbout = { showAbout = true },
                seasonal = vm.seasonalPacks.firstOrNull(),
                onSampleRound = { nav.navigate(Sample) }.takeIf { state.players.isEmpty() }
            )
        }
        composable<Sample> {
            val names = listOf(
                stringResource(R.string.sample_player_1),
                stringResource(R.string.sample_player_2),
                stringResource(R.string.sample_player_3)
            )
            val dealt = remember(names) { SampleRound.deal(names, vm.builtInPacks) }
            SampleRoundScreen(dealt, onDone = { nav.goHome() })
        }
        composable<Players> {
            val fromSetup = nav.previousBackStackEntry?.destination?.hasRoute<Setup>() == true
            PlayersScreen(
                state.players,
                vm::addPlayer,
                vm::removePlayer,
                vm::renamePlayer,
                fromSetup = fromSetup,
                onContinue = {
                    if (fromSetup) {
                        nav.popBackStack()
                    } else {
                        nav.navigate(Setup) { popUpTo<Players> { inclusive = true } }
                    }
                },
                onBack = { nav.popBackStack() }
            )
        }
        composable<Setup> {
            SetupScreen(
                players = state.players,
                settings = state.settings,
                packs = vm.allPacks(state),
                unplayed = vm.unplayed(state),
                onChange = vm::updateSettings,
                onPlayers = { nav.navigate(Players) },
                onModesInfo = { showModes = true },
                onChoosePacks = { nav.navigate(PickPacks) },
                onStart = { if (vm.startGame()) nav.navigate(Reveal) },
                onBack = { nav.popBackStack() },
                roundsPlayed = state.roundsPlayed
            )
        }
        composable<Reveal> {
            val game = currentGame ?: return@composable LaunchedEffect(Unit) { nav.goHome() }
            val leaveRound = rememberRoundGuard(onBack = { nav.popBackStack<Setup>(inclusive = false) })
            RevealScreen(
                game,
                onDone = { nav.navigate(Countdown) { popUpTo<Setup>() } },
                onQuit = { leaveRound { nav.goHome() } }
            )
        }
        composable<Countdown> {
            val game = currentGame ?: return@composable LaunchedEffect(Unit) { nav.goHome() }
            CountdownScreen(game.starter, onDone = { nav.navigate(Debate) { popUpTo<Setup>() } })
        }
        composable<Debate> {
            val game = currentGame ?: return@composable LaunchedEffect(Unit) { nav.goHome() }
            LaunchedEffect(game.isOver) { if (game.isOver) nav.navigate(Result) { popUpTo<Setup>() } }
            val leaveRound = rememberRoundGuard(onBack = { nav.popBackStack<Setup>(inclusive = false) })
            // Not saveable: time can run out with the question open, and it must not be there after the vote.
            var askReveal by remember { mutableStateOf(false) }
            if (askReveal) {
                LilloConfirmDialog(
                    text = stringResource(R.string.reveal_all_text),
                    confirmLabel = stringResource(R.string.vote_reveal_all),
                    tag = "reveal_all_confirm",
                    onConfirm = {
                        askReveal = false
                        vm.revealAll()
                    },
                    onDismiss = { askReveal = false }
                )
            }
            val alive = remember(game) { game.alive.map { it.player }.toSet() }
            if (state.settings.drawing) {
                DrawingScreen(
                    game = game,
                    alive = alive,
                    strokes = vm.strokes,
                    discussionSeconds = state.settings.discussionSeconds,
                    onVote = { nav.navigate(Vote) },
                    onTimeUp = {
                        vm.forceVote()
                        nav.navigate(TimeUp)
                    },
                    onRevealAll = { askReveal = true },
                    onQuit = { leaveRound { nav.goHome() } }
                )
            } else {
                DebateScreen(
                    game = game,
                    alive = alive,
                    discussionSeconds = state.settings.discussionSeconds,
                    onVote = { nav.navigate(Vote) },
                    onTimeUp = {
                        vm.forceVote()
                        nav.navigate(TimeUp)
                    },
                    onRevealAll = { askReveal = true },
                    onQuit = { leaveRound { nav.goHome() } }
                )
            }
        }
        composable<TimeUp> {
            TimeUpScreen(onDone = { nav.navigate(Vote) { popUpTo<TimeUp> { inclusive = true } } })
        }
        composable<Vote> {
            val game = currentGame ?: return@composable LaunchedEffect(Unit) { nav.goHome() }
            VotingScreen(
                game = game,
                alive = remember(game) { game.alive.map { it.player }.toSet() },
                forced = voteForced,
                onConfirm = { player ->
                    vm.eliminate(player)
                    nav.navigate(Expose) { popUpTo<Debate>() }
                },
                onBack = { nav.popBackStack() }
            )
        }
        composable<Expose> {
            val game = currentGame ?: return@composable LaunchedEffect(Unit) { nav.goHome() }
            // Null for a moment after "keep playing" while this screen leaves.
            val elimination = lastElimination ?: return@composable
            val toResult = { nav.navigate(Result) { popUpTo<Setup>() } }
            val toDebate = {
                vm.dismissElimination()
                nav.popBackStack<Debate>(inclusive = false)
            }
            ExposeScreen(
                game = game,
                elimination = elimination,
                onGuess = { text -> vm.guess(text).also { if (vm.game.value?.isOver == true) toResult() } },
                onSettleGuess = { right ->
                    if (vm.settleGuess(right)) {
                        if (vm.game.value?.isOver == true) toResult() else toDebate()
                    }
                },
                onContinue = { toDebate() },
                onGameOver = toResult
            )
        }
        composable<Result> {
            val game = currentGame ?: return@composable LaunchedEffect(Unit) { nav.goHome() }
            val context = LocalContext.current
            val scope = rememberCoroutineScope()
            val caption = stringResource(R.string.drawing_share_caption, game.civilianWord, PLAY_STORE_URL)
            ResultScreen(
                game = game,
                lastElimination = lastElimination,
                drawing = vm.strokes,
                onShareDrawing = { scope.launch { shareDrawing(context, vm.strokes, caption) } },
                roundsLeft = state.settings.rounds.takeIf { it > 0 && game.scored }
                    ?.let { Match.remaining(state.roundsPlayed, it) },
                onSeeWinner = { nav.navigate(Podium) { popUpTo<Setup>() } },
                onReport = { showReport = true },
                // A Chaos game has no ranking to show: straight to the next one.
                onContinue = {
                    if (game.scored) {
                        nav.navigate(Ranking)
                    } else if (vm.startGame()) {
                        nav.navigate(Reveal) { popUpTo<Setup>() }
                    }
                },
                onHome = { nav.goHome() }
            )
        }
        composable<Ranking> {
            RankingScreen(
                players = state.players,
                scores = state.scores,
                lastPoints = lastPoints,
                roundsLeft = state.settings.rounds.takeIf { it > 0 }?.let { Match.remaining(state.roundsPlayed, it) },
                roundsPlayed = state.roundsPlayed,
                onNextRound = { if (vm.startGame()) nav.navigate(Reveal) { popUpTo<Setup>() } },
                onReset = vm::resetScores,
                onBack = { nav.popBackStack() }
            )
        }
        composable<Podium> {
            PodiumScreen(
                players = state.players,
                scores = state.scores,
                onNewMatch = {
                    vm.resetScores()
                    nav.popBackStack<Setup>(inclusive = false)
                },
                onShare = { context.shareText(podiumText(resources, state.players, state.scores)) },
                onStats = { showStats = true },
                onHome = {
                    vm.resetScores()
                    nav.goHome()
                }
            )
        }
        composable<PickPacks> {
            PackPickerScreen(
                packs = vm.allPacks(state),
                selected = state.settings.packIds,
                onNewPack = { ids ->
                    ids?.let(vm::choosePacks)
                    nav.navigate(PackEdit())
                },
                onDone = { ids ->
                    ids?.let(vm::choosePacks)
                    nav.popBackStack()
                }
            )
        }
        composable<Packs> {
            PacksScreen(
                vm.builtInPacks,
                state.customPacks,
                onEdit = { id -> nav.navigate(PackEdit(id)) },
                onCopy = { pack -> nav.navigate(PackEdit(copyOf = pack.id)) },
                onImport = importPack,
                onBack = { nav.popBackStack() }
            )
        }
        composable<PackEdit> { entry ->
            val route = entry.toRoute<PackEdit>()
            val id = route.id
            val copyOf = route.copyOf
            val isNew = id == null
            val copyName =
                stringResource(R.string.pack_copy_name, vm.builtInPacks.firstOrNull { it.id == copyOf }?.name.orEmpty())
            val initial = remember(route) {
                when {
                    // A built-in pack as a starting point; nothing is saved until "Save".
                    copyOf != null -> vm.builtInPacks.firstOrNull { it.id == copyOf }
                        ?.copy(id = vm.newPackId(), name = copyName, custom = true)

                    id == null -> WordPack(vm.newPackId(), "", DEFAULT_PACK_EMOJI, emptyList(), custom = true)

                    else -> state.customPacks.firstOrNull { it.id == id }
                }
            } ?: return@composable LaunchedEffect(Unit) { nav.popBackStack() }
            PackEditScreen(
                initial = initial,
                isNew = isNew,
                onSave = {
                    vm.savePack(it)
                    nav.popBackStack()
                },
                onDelete = {
                    vm.deletePack(initial.id)
                    nav.popBackStack()
                },
                onBack = { nav.popBackStack() }
            )
        }
    }

    if ((!state.welcomeSeen && !welcomeClosedThisTime) || showWelcomeAgain) {
        WelcomeDialog(showCheckbox = !state.welcomeSeen) { dontShowAgain ->
            welcomeClosedThisTime = true
            showWelcomeAgain = false
            if (dontShowAgain) vm.markWelcomeSeen()
        }
    }
    if (showHowTo) HowToSheet(onDismiss = { showHowTo = false })
    if (showAbout) {
        SettingsSheet(
            onHowTo = { showHowTo = true },
            onModes = { showModes = true },
            onStats = { showStats = true },
            onWelcome = { showWelcomeAgain = true },
            onDismiss = { showAbout = false }
        )
    }
    if (showModes) ModesSheet(onDismiss = { showModes = false })
    if (showStats) StatsSheet(state.players, state.stats, vm::clearStats, onDismiss = { showStats = false })
    val reported = currentGame
    if (showReport && reported != null) {
        ReportSheet(
            word = reported.civilianWord,
            decoy = reported.similarWord,
            pack = reported.category,
            language = language,
            onDismiss = { showReport = false }
        )
    }
}

/** The screens of a round being played, from the first card to who was voted out. */
private fun NavDestination.isRound() = hasRoute<Reveal>() || hasRoute<Countdown>() || hasRoute<Debate>() ||
    hasRoute<TimeUp>() || hasRoute<Vote>() || hasRoute<Expose>()

/**
 * Nothing leads back to a round once left, so its ways out ask first. Name where [onBack] goes: time
 * can run out with the question open, and then the top of the stack is no longer the round's screen.
 */
@Composable
private fun rememberRoundGuard(onBack: () -> Unit) = rememberLeaveGuard(
    ask = true,
    onBack = onBack,
    text = stringResource(R.string.round_leave_text),
    confirmLabel = stringResource(R.string.round_leave),
    tag = "leave_round"
)

private fun NavHostController.goHome() {
    popBackStack<Home>(inclusive = false)
}
