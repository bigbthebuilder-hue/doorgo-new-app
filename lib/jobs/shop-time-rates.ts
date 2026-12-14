export const SHOP_TIME_ITEMS = {
  exteriorSingle: ['Exterior single', 60],
  exteriorDouble: ['Exterior double', 90],
  interiorSingle: ['Interior single', 15],
  interiorDouble: ['Interior double', 30],
  pocket: ['Interior pocket', 15],
  bypass: ['Interior bypass', 15],
  firstSidelight: ['First sidelight', 120],
  additionalSidelight: ['Additional sidelight', 60],
  transom: ['Transom without sidelights', 30],
  transomWithSidelights: ['Transom with sidelights', 60],
  multipointSingle: ['Multipoint single', 45],
  multipointDouble: ['Multipoint double', 90],
  cutToRoSingle: ['Cut to rough opening, single', 30],
  cutToRoDouble: ['Cut to rough opening, double', 45],
  ripJamb: ['Rip jamb', 15],
  singleDrill: ['Exterior single drill', 0],
  doubleDrill: ['Exterior double drill', 0],
  slabOnlyInterior: ['Slab Only interior', 15],
  slabOnlyExterior: ['Slab Only exterior', 25],
  slabOnlyMultipoint: ['Slab Only multipoint add-on', 60],
  eightFootDoor: ['8′ door allowance, per individual door', 5],
} as const;

export type ShopTimeItem = keyof typeof SHOP_TIME_ITEMS;
export type ShopTimeRates = Readonly<Record<ShopTimeItem, number>>;
export const SHOP_TIME_KEYS = Object.keys(SHOP_TIME_ITEMS) as ShopTimeItem[];

export const LEGACY_SHOP_TIME_RATES = Object.freeze(
  Object.fromEntries(SHOP_TIME_KEYS.map(key => [key, SHOP_TIME_ITEMS[key][1]])) as ShopTimeRates,
);

export const INITIAL_SHOP_TIME_RATES: ShopTimeRates = Object.freeze({
  ...LEGACY_SHOP_TIME_RATES,
  additionalSidelight: 90,
  multipointSingle: 90,
  multipointDouble: 120,
});

export function isShopTimeRates(value: unknown): value is ShopTimeRates {
  if (!value || typeof value !== 'object' || Array.isArray(value)) return false;
  const entries = Object.entries(value);
  return entries.length === SHOP_TIME_KEYS.length && entries.every(([key, minutes]) =>
    Object.hasOwn(SHOP_TIME_ITEMS, key) && typeof minutes === 'number' && Number.isSafeInteger(minutes) && minutes >= 0,
  );
}

export function readShopTimeRates(value: unknown): ShopTimeRates | null {
  if (!value || typeof value !== 'object' || Array.isArray(value)) return null;
  const rates = {
    eightFootDoor: LEGACY_SHOP_TIME_RATES.eightFootDoor,
    slabOnlyInterior: LEGACY_SHOP_TIME_RATES.slabOnlyInterior,
    slabOnlyExterior: LEGACY_SHOP_TIME_RATES.slabOnlyExterior,
    slabOnlyMultipoint: LEGACY_SHOP_TIME_RATES.slabOnlyMultipoint,
    ...value,
  };
  return isShopTimeRates(rates) ? rates : null;
}

export type ShopTimeLineBreakdown = {
  lineNumber: number;
  quantity: number;
  components: { item: ShopTimeItem; count: number; minutes: number }[];
  minutes: number;
};

/** Old callers may omit a reviewed revision; interactive editors pass the loaded revision. */
export function shopTimeRevisionMatches(reviewed:unknown,published:number):boolean{
 return reviewed===undefined||(Number.isSafeInteger(reviewed)&&Number(reviewed)>=0&&reviewed===published);
}
