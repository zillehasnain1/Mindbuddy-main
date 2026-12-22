import { Timestamp } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';

import {
  asIntruder,
  asOwner,
  asStranger,
  asUnverified,
  assertFails,
  assertSucceeds,
  ciphertext,
  clearData,
  OWNER,
  seed,
  startEmulator,
  stopEmulator,
} from './helpers.js';

/** The profile every subcollection test starts from. */
const profile = {
  ageConfirmed: true,
  schemaVersion: 1,
  createdAt: Timestamp.now(),
  updatedAt: Timestamp.now(),
};

const checkin = () => ({
  at: Timestamp.now(),
  localDate: '2026-12-22',
  tz: 'Asia/Karachi',
  mood: 'calm',
  createdAt: Timestamp.now(),
  updatedAt: Timestamp.now(),
});

const journalEntry = () => ({
  localDate: '2026-12-22',
  payload: ciphertext(),
  createdAt: Timestamp.now(),
  updatedAt: Timestamp.now(),
});

beforeAll(startEmulator);
afterAll(stopEmulator);
beforeEach(clearData);

describe('the profile', () => {
  it('lets the owner create one, with the age confirmed', async () => {
    await assertSucceeds(asOwner().doc(`users/${OWNER}`).set(profile));
  });

  it('refuses a profile without the age confirmation', async () => {
    await assertFails(
      asOwner().doc(`users/${OWNER}`).set({ ...profile, ageConfirmed: false }),
    );
  });

  it('refuses a date of birth, or anything else unknown', async () => {
    // Spec §7.1 and §11: only the flag is stored. A field the app does not
    // read must not be writable, whatever it is called.
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}`)
        .set({ ...profile, dateOfBirth: '2005-04-11' }),
    );
    await assertFails(
      asOwner().doc(`users/${OWNER}`).set({ ...profile, age: 21 }),
    );
  });

  it('refuses another user writing it', async () => {
    await assertFails(asIntruder().doc(`users/${OWNER}`).set(profile));
  });

  it('refuses another user reading it', async () => {
    await seed(`users/${OWNER}`, profile);
    await assertFails(asIntruder().doc(`users/${OWNER}`).get());
  });

  it('refuses a signed-out stranger', async () => {
    await seed(`users/${OWNER}`, profile);
    await assertFails(asStranger().doc(`users/${OWNER}`).get());
    await assertFails(asStranger().doc(`users/${OWNER}`).set(profile));
  });

  it('refuses an unverified address', async () => {
    // Every read and write needs a verified address (spec §11), which is why
    // the app shows a dedicated screen rather than letting a check-in fail.
    await seed(`users/${OWNER}`, profile);
    await assertFails(asUnverified().doc(`users/${OWNER}`).get());
    await assertFails(asUnverified().doc(`users/${OWNER}`).set(profile));
  });

  it('refuses taking the age confirmation back', async () => {
    await seed(`users/${OWNER}`, profile);
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}`)
        .set({ ...profile, ageConfirmed: false }, { merge: true }),
    );
  });

  it('accepts the fields the app actually writes', async () => {
    await assertSucceeds(
      asOwner()
        .doc(`users/${OWNER}`)
        .set({
          ...profile,
          nickname: 'Zara',
          consent: { version: 1, data: true, ai: false, notifications: false, at: '2026-12-01T00:00:00.000Z' },
          locale: 'ur',
          chatLanguage: 'roman-ur',
          theme: 'dark',
          reminder: { enabled: true, time: '20:00' },
          universityId: 'other',
          semesterEnd: Timestamp.now(),
          keyCreatedAt: Timestamp.now(),
        }),
    );
  });

  it('lets the owner delete it, because deletion must work', async () => {
    await seed(`users/${OWNER}`, profile);
    await assertSucceeds(asOwner().doc(`users/${OWNER}`).delete());
  });
});

describe('check-ins', () => {
  beforeEach(() => seed(`users/${OWNER}`, profile));

  it('lets the owner write one', async () => {
    await assertSucceeds(
      asOwner().doc(`users/${OWNER}/checkins/d1`).set(checkin()),
    );
  });

  it('refuses another user, a stranger and an unverified address', async () => {
    const path = `users/${OWNER}/checkins/d1`;
    await assertFails(asIntruder().doc(path).set(checkin()));
    await assertFails(asStranger().doc(path).set(checkin()));
    await assertFails(asUnverified().doc(path).set(checkin()));

    await seed(path, checkin());
    await assertFails(asIntruder().doc(path).get());
    await assertFails(asStranger().doc(path).get());
    await assertFails(asUnverified().doc(path).get());
  });

  it('refuses a mood it does not know', async () => {
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), mood: 'fantastic' }),
    );
  });

  it('refuses a localDate that is not yyyy-MM-dd', async () => {
    // Travelling must not shift which day an entry belongs to (spec §11).
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), localDate: '22/12/2026' }),
    );
  });

  it('refuses stress outside 0 to 10', async () => {
    for (const stress of [-1, 11, 7.5, '7']) {
      await assertFails(
        asOwner()
          .doc(`users/${OWNER}/checkins/d1`)
          .set({ ...checkin(), stress }),
      );
    }
    await assertSucceeds(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), stress: 7 }),
    );
  });

  it('refuses sleep outside 0 to 24', async () => {
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), sleepHours: 25 }),
    );
    await assertSucceeds(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), sleepHours: 6.5 }),
    );
  });

  it('refuses more than ten tags', async () => {
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), tags: Array.from({ length: 11 }, (_, i) => `t${i}`) }),
    );
  });

  it('refuses a note that is not ciphertext', async () => {
    // A plain-text note here would make "only you can see this" a lie.
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), note: 'I felt awful today' }),
    );
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), note: { ...ciphertext(), extra: 1 } }),
    );
    await assertSucceeds(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), note: ciphertext() }),
    );
  });

  it('refuses an unknown field', async () => {
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/checkins/d1`)
        .set({ ...checkin(), universityId: 'somewhere' }),
    );
  });
});

describe('the journal', () => {
  beforeEach(() => seed(`users/${OWNER}`, profile));

  it('lets the owner write an encrypted entry', async () => {
    await assertSucceeds(
      asOwner().doc(`users/${OWNER}/journal/j1`).set(journalEntry()),
    );
  });

  it('refuses plain text', async () => {
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/journal/j1`)
        .set({ ...journalEntry(), payload: 'dear diary' }),
    );
  });

  it('refuses a payload over the size cap', async () => {
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/journal/j1`)
        .set({ ...journalEntry(), payload: ciphertext(262145) }),
    );
  });

  it('refuses everyone but the owner', async () => {
    const path = `users/${OWNER}/journal/j1`;
    await seed(path, journalEntry());
    await assertFails(asIntruder().doc(path).get());
    await assertFails(asStranger().doc(path).get());
    await assertFails(asUnverified().doc(path).get());
    await assertFails(asIntruder().doc(path).set(journalEntry()));
  });
});

describe('letters, chat, burnout, exams and exercises', () => {
  beforeEach(() => seed(`users/${OWNER}`, profile));

  it('accepts a letter, and only the two open rules', async () => {
    const letter = {
      openRule: 'date',
      openOn: Timestamp.now(),
      payload: ciphertext(),
      createdAt: Timestamp.now(),
    };
    await assertSucceeds(
      asOwner().doc(`users/${OWNER}/letters/l1`).set(letter),
    );
    await assertSucceeds(
      asOwner()
        .doc(`users/${OWNER}/letters/l2`)
        .set({ openRule: 'hardDay', payload: ciphertext(), createdAt: Timestamp.now() }),
    );
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/letters/l3`)
        .set({ ...letter, openRule: 'whenever' }),
    );
  });

  it('keeps chat encrypted and unedited', async () => {
    const message = { at: Timestamp.now(), payload: ciphertext() };
    const path = `users/${OWNER}/chat/c1`;
    await assertSucceeds(asOwner().doc(path).set(message));
    // A sent message is not rewritten.
    await assertFails(asOwner().doc(path).update({ at: Timestamp.now() }));
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/chat/c2`)
        .set({ at: Timestamp.now(), payload: 'hello' }),
    );
  });

  it('keeps burnout answers and scores encrypted', async () => {
    // A screening score is not a diagnosis and is nobody's business but the
    // user's, so it never leaves the payload (spec §11).
    await assertSucceeds(
      asOwner()
        .doc(`users/${OWNER}/burnout/b1`)
        .set({ completedAt: Timestamp.now(), payload: ciphertext() }),
    );
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/burnout/b2`)
        .set({ completedAt: Timestamp.now(), payload: ciphertext(), overall: 86 }),
    );
  });

  it('accepts an exam, and refuses an empty title', async () => {
    const exam = {
      title: 'Data Structures final',
      at: Timestamp.now(),
      type: 'exam',
      createdAt: Timestamp.now(),
    };
    await assertSucceeds(asOwner().doc(`users/${OWNER}/exams/e1`).set(exam));
    await assertFails(
      asOwner().doc(`users/${OWNER}/exams/e2`).set({ ...exam, title: '' }),
    );
  });

  it('accepts a finished exercise within a day', async () => {
    const exercise = { exercise: 'breathing', at: Timestamp.now(), seconds: 60 };
    await assertSucceeds(
      asOwner().doc(`users/${OWNER}/exercises/x1`).set(exercise),
    );
    await assertFails(
      asOwner()
        .doc(`users/${OWNER}/exercises/x2`)
        .set({ ...exercise, seconds: 86401 }),
    );
    await assertSucceeds(
      asOwner()
        .doc(`users/${OWNER}/exercises/x3`)
        .set({ ...exercise, helped: true }),
    );
  });

  it('refuses every subcollection to anyone but the owner', async () => {
    const paths = [
      `users/${OWNER}/letters/l1`,
      `users/${OWNER}/chat/c1`,
      `users/${OWNER}/burnout/b1`,
      `users/${OWNER}/exams/e1`,
      `users/${OWNER}/exercises/x1`,
    ];
    for (const path of paths) {
      await seed(path, { payload: ciphertext() });
      await assertFails(asIntruder().doc(path).get());
      await assertFails(asStranger().doc(path).get());
      await assertFails(asUnverified().doc(path).get());
    }
  });
});

describe('everything else', () => {
  it('is denied, including anything a university might read', async () => {
    // Spec §11: there is no collection anyone else can read.
    for (const path of [
      'universities/uni-1',
      'reports/report-1',
      `users/${OWNER}/unknown/u1`,
      'admin/settings',
    ]) {
      await assertFails(asOwner().doc(path).get());
      await assertFails(asOwner().doc(path).set({ anything: true }));
    }
  });

  it('denies a collection-group query across users', async () => {
    await seed(`users/${OWNER}`, profile);
    await seed(`users/${OWNER}/journal/j1`, journalEntry());
    await assertFails(asIntruder().collectionGroup('journal').get());
  });
});
