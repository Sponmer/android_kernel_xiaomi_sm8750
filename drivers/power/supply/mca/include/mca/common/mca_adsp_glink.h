#ifndef _MCA_COMMON_MCA_ADSP_GLINK_H_
#define _MCA_COMMON_MCA_ADSP_GLINK_H_

#include <linux/types.h>

enum mca_adsp_prop_id {
	ADSP_PROP_ID_DC_INPUT_CURR_LIMIT = 0,
};

enum mca_adsp_abi_ver {
	MCA_ADSP_ABI_UNKNOWN = 0,
	MCA_ADSP_ABI_LEGACY,
	MCA_ADSP_ABI_OS4_0_3,
};

struct mca_adsp_glink_ops {
	void (*glink_state_down)(void *priv);
	void (*glink_state_up)(void *priv);
	void (*notification)(u32 prop_id, void *data, u32 len, void *priv);
};

int mca_adsp_glink_write_prop(int prop_id, void *value, size_t size);
int mca_adsp_glink_read_prop(int prop_id, void *value, size_t size);
int mca_adsp_glink_resister_ops(struct mca_adsp_glink_ops *ops, void *priv);
enum mca_adsp_abi_ver mca_adsp_glink_get_abi_ver(void);
bool mca_adsp_glink_is_legacy_abi(void);

int mca_adsp_glink_qbg_write_prop(int prop_id, void *value, size_t size);
int mca_adsp_glink_qbg_read_prop(int prop_id, void *value, size_t size);
int mca_adsp_glink_qbg_resister_ops(struct mca_adsp_glink_ops *ops, void *priv);

#endif /* _MCA_COMMON_MCA_ADSP_GLINK_H_ */
