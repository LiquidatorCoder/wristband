import type { ReactNode } from 'react';
export type Category = 'music' | 'comedy' | 'festival' | 'theatre';
export type Scene = 'stage' | 'booth' | 'amps' | 'hands' | 'mic' | 'stool' | 'tables' | 'field' | 'wheel' | 'mainstage' | 'curtain' | 'masks' | 'seats';
export type IconName = string;
export type SpriteName = 'home' | 'lens' | 'band' | 'pass' | 'disc' | 'mic' | 'tent' | 'mask' | 'floppy';
export interface IconProps { name: IconName; size?: 24 | 48; label?: string }
export interface SpriteProps { name: SpriteName; size?: 32 | 48 | 64; label?: string }
export interface ButtonProps { children: ReactNode; variant?: 'default' | 'primary' | 'danger'; icon?: IconName; block?: boolean; disabled?: boolean; pressed?: boolean; onClick?: () => void }
export interface IconButtonProps { icon: IconName; label: string; variant?: 'default' | 'primary'; on?: boolean; disabled?: boolean; onClick?: () => void }
export interface SegmentedProps { options: Array<string | { id: string; label?: string; icon?: IconName }>; value: string; label: string; onChange?: (id: string) => void }
export interface ToggleProps { children?: ReactNode; label?: string; on?: boolean; onChange?: (on: boolean) => void }
export interface CheckboxProps { children: ReactNode; checked?: boolean; onChange?: (checked: boolean) => void }
export interface ChipProps { category?: Category; children?: ReactNode; selected?: boolean; onClick?: () => void }
export interface FieldProps { label: string; value?: string; placeholder?: string; hint?: string; error?: string; variant?: 'line' | 'area' | 'box'; rows?: number; icon?: IconName; type?: string; disabled?: boolean }
export interface WindowProps { title?: string; tone?: 'ink' | 'active' | 'plain'; children: ReactNode; footer?: ReactNode; flush?: boolean; onClose?: () => void }
export interface SheetProps { title: string; children: ReactNode; footer?: ReactNode; onClose?: () => void }
export interface AppBarProps { title?: string; left?: ReactNode; right?: ReactNode }
export interface DialogProps { title: string; children: ReactNode; sprite?: SpriteName; actions: ReactNode[]; onClose?: () => void }
export interface TabBarProps { active: string; items?: Array<{ id: string; label: string; sprite: SpriteName }>; clock?: [string, string]; quiet?: boolean; onChange?: (id: string) => void; onLog?: () => void }
export interface ListRowProps { title: string; sub?: string; leading?: ReactNode; value?: string; chevron?: boolean; selected?: boolean; onClick?: () => void }
export interface ScrollPaneProps { height: number; label: string; children: ReactNode }
export interface StarRatingProps { value: number; size?: 12 | 24 | 36; editable?: boolean; label?: string; onChange?: (value: number) => void }
export interface RatingBarsProps { average: string; counts: number[] }
export interface BandProps { act: string; venue: string; date: string; category: Category; serial: string; rating?: number; going?: boolean; size?: 'sm' | 'lg' }
export interface BandStackProps { bands: BandProps[] }
export interface PassProps { name: string; handle: string; home: string; serial: string; face?: number; size?: 'sm'; editable?: boolean }
export interface FacePickerProps { handle: string; value?: number; onChange?: (face: number) => void }
export interface StatsProps { items: Array<[string, string]>; stacked?: boolean }
export interface SlipProps { band: BandProps; children: ReactNode; label?: string }
export interface NightCardProps { name: string; handle: string; when: string; band: BandProps; note?: string; photo?: Partial<DitherPhotoProps> | false; liked?: boolean; face?: number }
export interface AvatarProps { handle: string; size?: 32 | 48; face?: number }
export interface AvatarRowProps { handles: string[]; total?: number; max?: number; size?: 32 | 48 }
export interface DitherPhotoProps { alt: string; src?: string; scene?: Scene; category?: Category; seed?: string; height?: number; pixel?: number; original?: boolean }
export interface NightPhotoProps extends DitherPhotoProps { hasOriginal?: boolean }
export interface StageFrameProps { title: string; tags?: string[]; foot: string; big?: boolean; children: ReactNode }
export interface GrilleProps { children?: ReactNode }
export interface BlockProgressProps { value: number; label?: string; children?: string; blocks?: number }
export interface YearGridProps { year: number; nights: Array<{ m: number; d: number; category: Category; act?: string; going?: boolean }> }
export interface ShareCardProps { band: BandProps; handle: string; note?: string; src?: string; scene?: DitherPhotoProps['scene']; photoHeight?: number }
