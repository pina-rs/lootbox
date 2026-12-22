/** Internal: the one Core shape the program escrows. Not exported by `index`. */
import type { PrizeAsset } from "./templates.js";

export const UNSUPPORTED_CORE_ASSET_MESSAGE =
	"only plain uncollected Core assets without plugins are admitted";

/** Collections and plugins can change transfer rules after escrow, so the
 * program requires the Core placeholder collection and no trailing accounts.
 */
export function isUnsupportedCoreAsset(asset: PrizeAsset): boolean {
	return asset.kind === "core" &&
		(Boolean(asset.collection) || (asset.pluginAccounts?.length ?? 0) > 0);
}
