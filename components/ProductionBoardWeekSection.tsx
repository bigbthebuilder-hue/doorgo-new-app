import { ProductionBoardDay } from '@/components/ProductionBoardDay';
import { formatFriendlyDateRange } from '@/lib/production-board/date-utils';
import {
  classifyFlowOperationalStatus,
  weeklyFlowStatusLabel,
} from '@/lib/production-board/flow-presentation';
import type { ProductionBoardWeek } from '@/lib/production-board/types';
import type { ProductionBoardInteraction } from './production-board-interaction';
import { ProductionBookingCard } from './ProductionBookingCard';

function formatHours(value: number): string {
  return value.toFixed(2);
}

export function ProductionBoardWeekSection({
  week,
  interaction,
}: {
  week: ProductionBoardWeek;
  interaction?: ProductionBoardInteraction;
}) {
  const status = classifyFlowOperationalStatus({
    unresolved: !week.comparisonComplete,
    openingCarry: 0,
    endingCarry: week.overloadHours,
  });
  const weeklyOverload = (week.overloadHours ?? 0) > 0;

  return (
    <section
      className={`production-week rounded-md border bg-white p-1.5 ${
        status === 'building'
          ? 'border-rose-300'
          : status === 'reducing' ||
              status === 'unchanged' ||
              status === 'unresolved'
            ? 'border-amber-300'
            : 'border-emerald-300'
      }`}
    >
      <div className="flex flex-col gap-1 border-b border-slate-200 pb-1 xl:flex-row xl:items-center xl:justify-between">
        <div className="min-w-0">
          <div className="flex flex-wrap items-center gap-2">
            <h2 className="text-base font-semibold text-slate-900">
              Week {week.weekIndex + 1}
            </h2>
            {status !== 'clear' ? <span
              className={`rounded-full px-2 py-0.5 text-[10px] font-semibold ${
                status === 'building'
                  ? 'bg-rose-100 text-rose-700'
                  : status === 'reducing' ||
                      status === 'unchanged' ||
                      status === 'unresolved'
                    ? 'bg-amber-100 text-amber-800'
                    : 'bg-emerald-100 text-emerald-700'
              }`}
            >
              {status==='building'?'Over capacity':status==='unresolved'?'Capacity unknown':'Within capacity'}
            </span> : null}
          </div>

          <p className="mt-0.5 text-xs text-slate-600">
            {formatFriendlyDateRange(week.startDate, week.weekdayEndExclusive)}
          </p>

          <p className="mt-0.5 text-xs font-semibold text-slate-700">{formatHours(week.totalKnownShopHours)} / {formatHours(week.totalAvailableHours)} hrs · {weeklyOverload ? `${formatHours(week.overloadHours ?? 0)} hrs over` : `${formatHours(week.remainingHours ?? 0)} hrs free`}</p>
          <p className="text-[10px] text-slate-500">{week.bookingCount} booking{week.bookingCount === 1 ? '' : 's'}{week.closureCount ? ` · ${week.closureCount} closure${week.closureCount === 1 ? '' : 's'}` : ''}{week.unknownCapacityDayCount ? ` · ${week.unknownCapacityDayCount} capacity unknown` : ''}</p>

          {week.missingShopHoursCount > 0 ? (
            <p className="mt-1 text-xs font-medium text-amber-700">
              {week.missingShopHoursCount} booking
              {week.missingShopHoursCount === 1 ? '' : 's'} missing Shop Hours
            </p>
          ) : null}
        </div>

        {interaction ? <details className="w-full text-[11px] xl:w-auto">
          <summary className="cursor-pointer font-semibold text-sky-800">Capacity details</summary>
          <div className="mt-1 flex flex-wrap gap-x-3 gap-y-1">
          <WeeklyMetric
            label="Planned"
            value={`${formatHours(week.totalKnownShopHours)} hrs`}
          />
          <WeeklyMetric
            label={week.capacityComplete ? 'Available' : 'Known available'}
            value={`${formatHours(week.totalAvailableHours)} hrs`}
            emphasis={week.capacityComplete ? 'normal' : 'warning'}
          />
          <WeeklyMetric
            label={weeklyOverload ? 'Over' : 'Remaining'}
            value={
              !week.comparisonComplete
                ? 'Incomplete'
                : weeklyOverload
                  ? `${formatHours(week.overloadHours ?? 0)} hrs`
                  : `${formatHours(week.remainingHours ?? 0)} hrs`
            }
            emphasis={
              weeklyOverload
                ? 'danger'
                : week.comparisonComplete
                  ? 'normal'
                  : 'warning'
            }
          />




          </div><p className="mt-1 text-[10px] text-slate-500">
            Remaining/Over compares identifiable outstanding production with shared capacity.
          </p>
        </details> : null}
      </div>

      {week.dailyOverloadCount > 0 && !weeklyOverload ? (
        <p className="mt-2 rounded-lg border border-amber-200 bg-amber-50 px-3 py-2 text-xs text-amber-800">
          This week has enough total capacity, but {week.dailyOverloadCount}{' '}
          {week.dailyOverloadCount === 1 ? 'day needs' : 'days need'} balancing.
        </p>
      ) : null}

      {!week.comparisonComplete ? (
        <p className="mt-2 rounded-lg border border-amber-200 bg-amber-50 px-3 py-2 text-xs text-amber-800">
          Weekly remaining capacity is unavailable until all visible capacity and
          booking Shop Hours are known.
        </p>
      ) : null}

      {week.weekendBookingExceptionCount > 0 ? (
        <div className="mt-2 rounded-lg border border-amber-300 bg-amber-50 px-3 py-2">
          <p className="text-xs font-semibold text-amber-900">
            Weekend booking exceptions
          </p>
          <div className="mt-2 grid gap-2 sm:grid-cols-2">
            {week.weekendExceptions.flatMap((exception) =>
              exception.cards.map((card) => (
                <div
                  key={card.bookingId}
                  className="rounded-md border border-amber-200 bg-white p-2 text-xs"
                >
                  <p className="font-semibold text-amber-900">
                    {formatWeekendDate(exception.date)} — scheduled on a weekend
                  </p>
                  <div className="mt-1.5">
                    <ProductionBookingCard card={card} interaction={interaction} />
                  </div>
                </div>
              )),
            )}
          </div>
        </div>
      ) : null}

      <div className="mt-1 overflow-x-auto pb-1">
        {week.days.length > 0 ? (
          <div className="grid min-w-[980px] grid-cols-5 items-start gap-1 2xl:min-w-0">
            {week.days.map((day) => (
              <ProductionBoardDay
                key={day.date}
                day={day}
                interaction={interaction}
              />
            ))}
          </div>
        ) : (
          <p className="rounded-xl border border-dashed border-slate-300 bg-slate-50 px-4 py-5 text-sm text-slate-500">
            No production bookings or resolved capacity rows appear in this week.
          </p>
        )}
      </div>
    </section>
  );
}

function formatWeekendDate(dateText: string): string {
  const [year, month, day] = dateText.split('-').map(Number);
  return new Intl.DateTimeFormat('en-US', {
    weekday: 'short',
    month: 'short',
    day: 'numeric',
    timeZone: 'UTC',
  }).format(new Date(Date.UTC(year, month - 1, day)));
}

function WeeklyMetric({
  label,
  value,
  emphasis = 'normal',
}: {
  label: string;
  value: string;
  emphasis?: 'normal' | 'warning' | 'danger';
}) {
  return (
    <div
      className={`flex items-baseline gap-1 border-l-2 pl-1.5 ${
        emphasis === 'danger'
          ? 'border-rose-400'
          : emphasis === 'warning'
            ? 'border-amber-400'
            : 'border-slate-300'
      }`}
    >
      <p className="text-[9px] font-medium uppercase tracking-[0.06em] text-slate-500">
        {label}
      </p>
      <p
        className={`font-semibold ${
          emphasis === 'danger'
            ? 'text-rose-700'
            : emphasis === 'warning'
              ? 'text-amber-800'
              : 'text-slate-900'
        }`}
      >
        {value}
      </p>
    </div>
  );
}
